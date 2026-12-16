# CLAUDE.md

A Claude Code plugin marketplace (`.claude-plugin/marketplace.json`) with one plugin, `plugins/pasaporte`, whose skill `gopass` (`pasaporte:gopass`) is the general guide to a gopass store and the El Pasaporte tools. `SKILL.md` holds what a session needs first; `reference.md` holds the rest of the commands and formats.

## Commands

```bash
just check   # claude plugin validate, on the marketplace and every plugin
```

## Rules

- **Raise `version` in `plugins/pasaporte/.claude-plugin/plugin.json` with every change to the plugin.** Claude Code keeps users on their cached copy until the version string changes, so a commit without a new version reaches nobody. The version lives only there, never in `marketplace.json` too.
- **Public repository.** The skill is general: no store path, folder name, recipient, key, email address or entry of a real store. A person's own store is described in their own private skill or notes, which the skill tells Claude to read.
- **Check every command against gopass before you write it**, and name the version in `reference.md`'s first paragraph. `gopass pwgen` writes nothing, so it is safe to try; never try `generate`, `insert` or `recipients` on a real store.
- **The passphrase rules match the apps.** Six words from the EFF large word list (SHA-256 `addd35536511597a02fa0a9ff1e5284677b8883b83e986e43f15a3db996b903e`), separator `-`, as pasaporte-android and puente generate. Change the default in all three together.
- **The `.icons.json` section follows pasaporte-android's `StoreIcons.kt`.** A change to the format is made there first (see the workspace `CLAUDE.md`).
- The skill's prose follows the org: short sentences, one paragraph per line.
- Conventional commits (`feat(gopass):`, `docs:`, `ci:`); the body says why.
