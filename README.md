# yonote-org Homebrew tap

```sh
brew tap yonote-org/tap
```

| Formula | Description |
|---|---|
| [`zsh-addons`](Formula/zsh-addons.rb) | [Zsh configuration addons](https://github.com/yonote-org/.zsh): git-aware prompt, history search widgets, colour-preserving `less`, and Homebrew helpers (`brew-new`, cask autoupdate management) |

| Cask | Description |
|---|---|
| [`adb-fs-tc-plugin`](Casks/adb-fs-tc-plugin.rb) | [ADB filesystem (WFX) plugin](https://github.com/yonote-org/adb-fs-tc-plugin) for Double Commander on macOS — registers itself in Double Commander automatically |
| [`intuos4-companion`](Casks/intuos4-companion.rb) | [Intuos4 Companion](https://github.com/yonote-org/Intuos4Companion): OpenTabletDriver plugin for the Wacom Intuos4 Wireless (PTK-540WL) on macOS, with Bluetooth, button displays and wheel modes |
| [`opentabletdriver-patched`](Casks/opentabletdriver-patched.rb) | [Unofficial build of OpenTabletDriver](https://github.com/nyouna/OpenTabletDriver/releases/tag/v0.6.8.1.2) 0.6.8.1 for macOS that can also use the F13 to F19 keys in bindings, needed by Intuos4 Companion to rotate the canvas in Photoshop, and lets the pen reveal a hidden Dock |

## zsh-addons

```sh
brew install yonote-org/tap/zsh-addons
zsh-addons-setup
```

`brew install` puts the modules under `$(brew --prefix)/share/zsh-addons`
and, as declared dependencies, the tools they rely on: `git`, `expect`
(`unbuffer`, for `uless.zsh`) and `jq` (for `brew-autoupdate`) —
`brew uninstall` removes them again unless you had installed them yourself.
`zsh-addons-setup`
then adds the one line that loads them to `~/.zshrc` (honours `ZDOTDIR`; safe
to re-run):

```sh
[[ -f "/opt/homebrew/share/zsh-addons/configs.zsh" ]] && source "/opt/homebrew/share/zsh-addons/configs.zsh"  # zsh-addons
```

Homebrew formulae cannot edit `~/.zshrc` themselves (they install inside a
write sandbox and have no uninstall hook), which is why this is a command you
run rather than something `brew install` does — add the line by hand if you
prefer. Individual modules can be sourced instead of `configs.zsh`. Personal
overrides go in `~/.zsh/local-user-config.zsh`, which `configs.zsh` sources
last if it exists — it lives outside Homebrew's prefix, so upgrades never
touch it. The [repo README](https://github.com/yonote-org/.zsh#readme)
describes each module.

To uninstall, take the line out first, then remove the formula:

```sh
zsh-addons-setup --remove
brew uninstall zsh-addons
```

(If you uninstall first, the `[[ -f ... ]]` guard keeps the shell quiet until
you delete the line by hand.)

## adb-fs-tc-plugin

```sh
brew install --cask yonote-org/tap/adb-fs-tc-plugin
```

Install **registers** the plugin in Double Commander's config
(`~/Library/Preferences/doublecmd/doublecmd.xml`) and
`brew uninstall --cask` **deregisters** it again — both automatically, with a
`doublecmd.xml.bak` backup written before any change. If Double Commander is
running, it is asked to quit gracefully (macOS may show a one-time
permission prompt for controlling it) — Double Commander only reads its
config at startup and overwrites it on quit, so edits must happen while it is
closed. `brew upgrade` reopens it afterwards; after an install, reinstall or
uninstall, open it again yourself (Homebrew doesn't let casks launch
applications). If it refuses to quit (e.g. an
unsaved editor prompt) or had never been started, the change is skipped —
run `brew reinstall --cask adb-fs-tc-plugin` to retry (or remove the entry
by hand after an uninstall: **Configuration → Options… → Plugins → File
System Plugins (WFX)**). Only the entry pointing at this cask's own
`adb-fs-tc-plugin.wfx` is ever touched.

## intuos4-companion

```sh
brew install --cask yonote-org/tap/intuos4-companion
```

Installs the plugin for [OpenTabletDriver](https://opentabletdriver.net/) 0.6.8.1
or later, which has to be installed separately. Restart OpenTabletDriver
afterwards, select **Intuos4 Companion** in the **Tools** tab, tick **Enable**,
then click **Save** and **Apply**. If you already installed the plugin in the
Plugin Manager, uninstall that copy there first, or it will be loaded twice.

`brew upgrade` restarts OpenTabletDriver if it is running, to load the new
version: save your settings first, those that are only applied are lost.
`brew uninstall` closes it.

## opentabletdriver-patched

```sh
brew install --cask yonote-org/tap/opentabletdriver-patched
```

[OpenTabletDriver](https://opentabletdriver.net/) 0.6.8.1 with two changes for macOS:

- The F13 to F19 keys can be used in bindings, where the official version ends at
  F12 ([proposed to OpenTabletDriver](https://github.com/OpenTabletDriver/OpenTabletDriver/pull/5416)).
- The pen reveals a hidden Dock, as the cursor stays on the nearest display
  ([proposed to OpenTabletDriver](https://github.com/OpenTabletDriver/OpenTabletDriver/pull/5418)).

This cask will be removed once an official release contains both.

It replaces the official app, so quit and uninstall that one first (with
`brew uninstall --cask opentabletdriver` if it was installed by Homebrew, or by
moving it to the Trash). Settings and plugins are kept.

It is not notarized by Apple: after the first attempt to open it, allow it in
**System Settings → Privacy & Security → Open Anyway**. It also needs the **Input
Monitoring** and **System & App Protection Override** permissions there
(*Accessibility* on macOS 26 and earlier). If OpenTabletDriver is already listed,
remove it first. The second permission gives the app full control of your Mac and
access to your data, so only allow it if you trust this build.
