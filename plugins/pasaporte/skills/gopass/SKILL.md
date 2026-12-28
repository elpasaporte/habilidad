---
name: gopass
description: Use whenever the user asks to generate a password or a passphrase, to read, store or move a secret in gopass, to add or remove a recipient or a device, or to fix an encryption or sync problem in a gopass store. The general guide to a gopass store (GPG or age) and the El Pasaporte tools around it, with EFF diceware passphrases, running gopass from a shell with no terminal, sync conflicts, and the folder icons in `.icons.json`.
---

# gopass and El Pasaporte

This skill reads and writes real credentials. A write changes encrypted files, and with gopass's default settings every write is a git commit that is pushed at once, so it reaches every device and every other recipient of the store.

If the user has a skill or a note that describes their own store (where it is, its folders, its recipients), read it too: it wins over the general advice here.

## Which encryption the store uses

Look before you use a command that names a file or a key: `ls -a <store folder>` shows `.gpg-id` for a GPG store, or `.age-recipients` for an [age](https://age-encryption.org) store. The gopass commands are the same for both. The files are `<path>.gpg` or `<path>.age`, and the commands below that call `gpg` are for a GPG store only. For an age store, read [age stores](#age-stores) as well.

## Make a password or a passphrase

Two kinds, for two uses:

- **A passphrase** of words from the [EFF large word list](https://www.eff.org/dice), for a secret a person types or remembers: a disk, a GPG key, a computer login, the store's own key. **Six words** is the default: each word adds log2(7776) ≈ 12.9 bits, so six words give about 77 bits, as [diceware.rempe.us](https://diceware.rempe.us/#eff) recommends. Seven words give about 90 bits.
- **A random password** of 24 or more characters, for a website or a token that nobody types: it lives in the store and the apps fill it.

gopass's `xkcd` generator draws from the same EFF list (the file `eff_large_wordlist.txt` in `goxkcdpwgen`, SHA-256 `addd35536511597a02fa0a9ff1e5284677b8883b83e986e43f15a3db996b903e`), with a cryptographic random source. Its default is four words (about 52 bits), so give the word count every time.

```bash
gopass pwgen --xkcd --xkcd-sep - --one-per-line 6 3      # three 6-word passphrases to choose from; writes nothing
gopass pwgen --one-per-line 24 3                         # three 24-character passwords; writes nothing
gopass generate -g xkcd --xkcd-sep - <path> 6            # a 6-word passphrase as the password of <path>
gopass generate -s <path> 32                             # 32 characters with symbols
```

- **To make six words the default** of `gopass generate -g xkcd`, set `gopass config pwgen.xkcd-len 6` and `gopass config pwgen.xkcd-sep -`. To make `xkcd` the default generator of a store, `gopass config generate.generator xkcd`.
- **A separator keeps the strength honest.** With no separator gopass capitalises each word; that adds no entropy, and words glued together can be read in more than one way.
- **Do not edit a generated passphrase** to "make it memorable": a word chosen by a person is not random, and the strength figure no longer holds. Generate again instead.
- **Show a passphrase in the reply only when the user asked to see it.** To store it, generate it into the entry; to hand it over, `gopass show -c <path>` copies it to the clipboard.
- **`gopass generate` over an entry that exists replaces its password.** Ask first (see [Confirm first](#confirm-first)); the old one stays in the git history.

The El Pasaporte apps make the same two kinds: [pasaporte-android](https://github.com/elpasaporte/pasaporte-android) on the phone, and [puente](https://github.com/elpasaporte/puente) in the browser, which keeps a generated password until it is saved in gopass.

## Reading and writing

```bash
gopass show -o <path>                 # the password only (first line)
gopass show <path> <key>              # one value of the body, e.g. username
gopass show -c <path>                 # copy the password; print nothing
gopass ls --flat | grep <word>        # find an entry by its path

printf '%s' "$VALUE" | gopass insert -f <path>                                          # one line; printf, not echo, so no newline is stored
printf '%s\nurl: %s\nusername: %s\n' "$PW" "$URL" "$USER" | gopass insert -m -f <path>  # password, then the body
gopass mv <old> <new>                 # rename or move
```

- **Line 1 is the password; the lines after it are `key: value`.** Store `url:` and `username:` with the credential, so the entry explains itself and the apps can fill it.
- **Find the folder before you write.** `gopass ls --flat | grep <word>` shows whether the entry exists already. Follow the folders the store already has, and do not make a new top-level folder for one entry.
- **Never print a body to look at its shape.** Seed phrases, private keys and OTP secrets sit in the body under any key name, so a filter on key names leaks them. To see what an entry holds, print only the key names: `gopass show -n <path> | cut -d: -f1`. To check that an entry decrypts, count its lines: `gopass show -n <path> | wc -l`.
- **An empty first line is normal for some entries**, which keep their details in the body. `gopass show -o` prints nothing and fails for them.
- **Move many entries in one commit.** In a store with one recipients file, a move does not re-encrypt: `git pull --rebase` in the store folder, `git mv` each `<old>.gpg` to `<new>.gpg` (`.age` in an age store), update `.icons.json`, then one commit and one push. `gopass mv` per entry makes one commit and one push each.
- **One home for a shared credential.** When two entries need the same password, the second holds `gopass://<path of the first>` as its first line (with `core.follow-references` on), and a rotation updates both.
- **A note, a `CLAUDE.md` or a memory file never holds the secret.** It names the gopass path.
- The rest (revisions, OTP, `gopass env`, audit, fsck, mounts, the YAML format) is in `reference.md`.

## Confirm first

Ask the user before any of these, because each one changes what every device and every recipient gets, and none has an undo:

- `gopass rm`, and an `insert -f` or `generate -f` over an entry that exists;
- `gopass recipients add` or `remove`;
- `gopass fsck --decrypt`;
- `git reset --hard` or a forced push in the store folder.

## Recipients: devices and people

A recipient is a key (GPG or age) that can read the whole store (or one mount): a device of the user, or a person they share it with. Adding a recipient re-encrypts every secret. The commands here are for a GPG store.

```bash
gpg --import <their public key file>                                     # or: gopass sync, when the key is in .public-keys/ already
gpg --list-keys --with-colons <email> | awk -F: '/^fpr/{print $10; exit}'   # the full 40-character fingerprint
gopass --yes recipients add <fingerprint>                                # takes 30 s or more: run it in the background
gpg --list-packets <store>/<path>.gpg | grep keyid                       # check on a real entry that the new key is there
```

- **`--yes` is the global flag, before `recipients`.** Without it the command waits for a confirmation on `/dev/tty` that a session cannot give, and ends with `Error: no key added`. The same error comes from a short `0x…` key id: use the 40 characters.
- **`Failed to write <path>: … is beyond a symbolic link` during a re-encrypt** is harmless when the entry is a symbolic link to another entry: git will not add a path through a link, and the real target is re-encrypted and committed.
- **Removing a recipient does not take back what they had.** The removed key still decrypts the old git revisions and any copy it kept. Only rotating the secrets revokes access.
- Expired keys, the `email => 0x…` display and `fsck --decrypt` are in `reference.md`.

## Age stores

Checked against the documentation of gopass 1.18.3, which still calls the age backend experimental.

- **A recipient is a public key `age1…`**, one per line in `.age-recipients`. **An identity is the private half**, in gopass's own encrypted keyring and never in the store. The two lists are separate: gopass also encrypts for the identities of the machine that writes, but it does not add them to the recipients, so keep the two in step.

  ```bash
  gopass age identities                       # the identities of this machine
  gopass age identities add --file key.txt    # add one from a file; for a plugin identity, give its age1… recipient as the last argument
  gopass --yes recipients add <age1…>         # encrypts every entry again; confirm with the user first
  ```

- **Never put a secret key on the command line** (`identities add AGE-SECRET-KEY-…`): other users of the machine can read it in the process list. Use `--file`, with `-` for stdin.
- **The agent keeps unlocked identities in memory**: `gopass age agent status`, `gopass age agent unlock`, `gopass age agent lock`. A write needs only the public recipients, so it works while the agent is locked. A read does not.
- **A hardware key** (`age-plugin-se`, `age-plugin-yubikey`) works through its plugin. An entry encrypted for a hardware recipient asks for the hardware on every read, which a session cannot answer: tell the user to touch the sensor. gopass runs a plugin for somebody else's recipient only when `age.plugins` lists it.
- **`recipients.hash` is invalid** means that the recipients file is not the one this machine pinned. Read the list with the user, because this check is what shows a key that somebody added. Run `gopass recipients ack` only when every recipient is right.
- **More than one identity in the keyring** needs gopass 1.18.3 or later. Version 1.18.0 fails with `failed to parse session identities`.

## Without a terminal

A Claude session's shell has no terminal, and a host reached over SSH may have no desktop. gopass then cannot ask for the passphrase of the key. This section is for GPG; an age store has its [agent](#age-stores).

- **`gopass show` fails or hangs**: `gpg-agent` has no cached passphrase and pinentry cannot open. Ask the user to unlock it on that machine: any decrypt in their own terminal does it. After that, plain `gopass show` works from a session until the agent's cache expires. Never ask the user to paste the passphrase into the chat.
- **On a host with no desktop**, `~/.gnupg/gpg-agent.conf` needs `pinentry-program /usr/bin/pinentry-tty` (or `pinentry-curses`); a graphical pinentry there makes every decrypt fail.
- **`gpg --edit-key` waits for a terminal.** To trust a key from a session, use `echo "<fingerprint>:6:" | gpg --import-ownertrust`.

## Sync and conflicts

With `core.autosync` and `core.autopush` on, a write pulls first and pushes after. `gopass sync` does it by hand: pull, import new public keys, push. `gopass --nosync show <path>` skips the sync for one read.

**`! [rejected] … (non-fast-forward)`** means another device pushed meanwhile. In the store folder: `git pull --rebase`, then `git push`. Never force the push: it deletes what the phone or another machine wrote.

**`Pulling is not possible because you have unmerged files`** means an earlier merge stopped half way:

```bash
cd <store folder>                           # gopass config mounts.path, or ~/.local/share/gopass/stores/root
git status                                  # confirm the conflict
git merge --abort                           # or: git rebase --abort
git pull --rebase                           # the first thing to try
```

When the rebase stops on the same file (two devices changed one entry), keep one side: an encrypted file cannot be merged. Only when that fails too, and after `git log @{u}..HEAD --oneline` has shown the user which local commits would be lost, `git reset --hard origin/<branch>` and redo the lost writes.

**A push that failed without a word**: after a `recipients` change, check `git log @{u}..HEAD` in the store folder for commits that did not leave, and `git push`.

## Folder icons: `.icons.json`

A store can have a `.icons.json` at its top. [pasaporte-android](https://github.com/elpasaporte/pasaporte-android) writes and reads it to draw an icon next to each top-level folder, [pilar](https://github.com/elpasaporte/pilar) passes it on, and [puente](https://github.com/elpasaporte/puente) draws it. gopass ignores the file, because it is not an encrypted entry.

```json
{
  "folders": {
    "aws": { "color": "orange", "icon": "cloud" },
    "work": { "color": "blue", "icon": "building-2" }
  },
  "version": 1
}
```

- `icon` is a [Lucide](https://lucide.dev/icons) name in kebab case. A name that is not in the set shows the default folder icon.
- `color` is one of `red`, `orange`, `yellow`, `green`, `cyan`, `blue`, `purple`, `pink`, `gray`.
- Keys are only top-level folder names, not deeper paths and not secrets.
- Keep the format the app writes: sorted keys, two-space indent, a trailing newline. Then each change is one line of diff.
- **When a write makes a new top-level folder, give it an icon in the same session.** The file is not encrypted, so a plain `git commit` in the store folder is right.

Find the folders that have no icon, and the entries whose folder is gone:

```bash
cd <store folder> && git pull -q --rebase && python3 -c "
import json, os
icons = json.load(open('.icons.json'))['folders']
tops = {n for n in os.listdir('.') if os.path.isdir(n) and not n.startswith('.')}
print('missing:', sorted(tops - set(icons)), 'stale:', sorted(set(icons) - tops))"
```

## Pitfalls — quick reference

| Symptom | Cause | Fix |
|---|---|---|
| A passphrase of four words | `gopass generate -g xkcd` with no length and no `pwgen.xkcd-len` | Give the word count (`… <path> 6`) or set `pwgen.xkcd-len` |
| `Error: no key added` from `recipients add` | Short fingerprint passed, or the confirmation prompt on `/dev/tty` got no answer | Use the full 40-char fingerprint and the global flag: `gopass --yes recipients add <fpr>` |
| `gopass show` fails or hangs in a session's shell | No terminal for pinentry, and `gpg-agent` has no cached passphrase | See [Without a terminal](#without-a-terminal) |
| `Not using invalid key 0xXXX` warnings | A recipient's key expired | If they have a valid newer key, delete the expired one from the local keyring; if not, they get no new secrets |
| `Pulling is not possible because you have unmerged files` | The store's git repository stopped in a merge | `git merge --abort`, then `git pull --rebase` (see [Sync](#sync-and-conflicts)) |
| `! [rejected] non-fast-forward` on push | Local and remote both have new commits | Pull with a rebase in the store folder, then push |
| Trailing newline in an inserted password | `echo` piped the value | Use `printf '%s'` |
| `gopass show` prints the literal `gopass://…` | `core.follow-references` is off | `gopass config core.follow-references true` |
| A body with a `---` line reads oddly | The YAML parser took it | `gopass show -n` to see it raw, or rewrite it without `---` |
