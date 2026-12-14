# habilidad

![El Pasaporte logo: a passport with a key on its cover](https://raw.githubusercontent.com/elpasaporte/.github/main/brand/logo.svg)

"Habilidad" is Spanish for "skill". This repository is a [Claude Code](https://claude.com/claude-code) plugin marketplace with El Pasaporte's skill for [gopass](https://github.com/gopasspw/gopass): Claude reads it before it works on a gopass store, so it makes strong passwords and passphrases, writes secrets in the shape the El Pasaporte apps read, and does not break the store's sync or its recipients.

## Install

```bash
claude plugin marketplace add elpasaporte/habilidad
claude plugin install pasaporte@habilidad
```

The skill is then `pasaporte:gopass`, and Claude loads it when a request is about gopass, a password or a passphrase.

## What the skill covers

- **Passwords and passphrases.** A passphrase is six words from the [EFF large word list](https://www.eff.org/dice), about 77 bits, as [diceware.rempe.us](https://diceware.rempe.us/#eff) recommends; gopass's `xkcd` generator draws from the same list. A random password of 24 or more characters is for what nobody types.
- **Secrets**: reading without printing what should stay hidden, writing the `url:` and `username:` lines the apps fill from, moves in one commit, `gopass://` references.
- **Recipients**: adding a device or a person, and what removing one does not undo.
- **A shell with no terminal**, as a Claude session has: pinentry and `gpg-agent`.
- **Sync conflicts** between the phone, the browser and the computers.
- **Folder icons**: the `.icons.json` format that [pasaporte-android](https://github.com/elpasaporte/pasaporte-android) and [puente](https://github.com/elpasaporte/puente) draw.

The skill is general. Facts about your own store (its folders, its recipients) belong in a skill or a note of your own, which Claude reads beside this one.

## Development

`just check` runs `claude plugin validate` on the marketplace and on every plugin, as CI does.

## License

MIT
