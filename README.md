# habilidad

<p align="center">
  <img src=".github/assets/banner.webp" alt="habilidad: a panda teaches a small robot about keys" width="880">
</p>

<p align="center">
  <a href="https://github.com/elpasaporte/habilidad/actions/workflows/ci.yaml"><img src="https://img.shields.io/github/actions/workflow/status/elpasaporte/habilidad/ci.yaml?branch=main&style=flat-square&label=ci" alt="ci"></a>
  <a href="https://claude.com/claude-code"><img src="https://img.shields.io/badge/Claude_Code-plugin-0891b2?style=flat-square" alt="Claude Code"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-6366f1?style=flat-square" alt="license"></a>
  <a href="https://elpasaporte.github.io"><img src="https://img.shields.io/badge/part_of-El_Pasaporte-312e81?style=flat-square" alt="El Pasaporte"></a>
</p>

*Habilidad* is Spanish for "skill". habilidad teaches [Claude Code](https://claude.com/claude-code) to work carefully with a [gopass](https://github.com/gopasspw/gopass) password store.

With it, Claude makes strong passwords and passphrases, writes secrets in the shape that the [El Pasaporte](https://github.com/elpasaporte) apps read, and does not break the store's sync or its recipients.

## 🚀 Install

```bash
claude plugin marketplace add elpasaporte/habilidad
claude plugin install pasaporte@habilidad
```

The skill is called `pasaporte:gopass`. Claude loads it when a request is about gopass, a password or a passphrase.

## 📚 What the skill covers

- 🎲 **Passwords and passphrases.** A passphrase is six words from the [EFF large word list](https://www.eff.org/dice), about 77 bits, as [diceware.rempe.us](https://diceware.rempe.us/#eff) recommends; gopass's `xkcd` generator draws from the same list. A random password of 24 or more characters is for what nobody types.
- 🔑 **Secrets**: reading without printing what should stay hidden, writing the `url:` and `username:` lines the apps fill from, moves in one commit, `gopass://` references.
- 👥 **Recipients**: adding a device or a person, and what removing one does not undo.
- 💻 **A shell with no terminal**, as a Claude session has: pinentry and `gpg-agent`.
- 🔄 **Sync conflicts** between the phone, the browser and the computers.
- 🎨 **Folder icons**: the `.icons.json` format that [pasaporte-android](https://github.com/elpasaporte/pasaporte-android) and [puente](https://github.com/elpasaporte/puente) draw.

The skill is general. Facts about your own store (its folders, its recipients) belong in a skill or a note of your own, which Claude reads beside this one.

## 🛠️ Development

`just check` runs `claude plugin validate` on the marketplace and on every plugin, as CI does.

## License

[MIT](LICENSE). The illustration in the banner was made with an image model.
