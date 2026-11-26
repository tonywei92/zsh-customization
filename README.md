# zsh + Ghostty customization

A macOS terminal setup built on [Ghostty](https://ghostty.org), zsh with Oh My Zsh, and [Starship](https://starship.rs), themed with [Catppuccin](https://catppuccin.com) throughout. Shell startup is about **0.2s**.

**What you get**

- A Catppuccin theme that switches between light and dark with macOS, a translucent blurred window, and a glowing cursor trail shader.
- A Starship powerline prompt showing git status and Python/Node versions.
- Fuzzy history and file search (fzf), smart `cd` (zoxide), `ls` with icons (eza), and syntax-highlighted `cat` (bat).
- Autosuggestions and syntax highlighting as you type.
- nvm, pyenv, and conda tuned or lazy-loaded, so startup stays fast. The default setup takes about 1.5s.

```
.
├── install.sh                       # one-shot installer (backs up everything it replaces)
├── ghostty/
│   ├── config                       # -> ~/.config/ghostty/config
│   └── shaders/cursor_trail.glsl    # -> ~/.config/ghostty/shaders/
├── starship/starship.toml           # -> ~/.config/starship.toml
└── zsh/zshrc.example                # reference ~/.zshrc
```

---

## Quick install

Requires macOS, [Homebrew](https://brew.sh), and [Ghostty](https://ghostty.org) 1.2 or newer. The cursor shader needs 1.2+.

```sh
git clone https://github.com/tonywei92/zsh-customization.git
cd zsh-customization
./install.sh
```

The installer is safe to re-run. It:

1. Installs `starship fzf zoxide eza bat fastfetch` with brew.
2. Installs Oh My Zsh if it's missing, plus the `zsh-autosuggestions` and `zsh-syntax-highlighting` plugins.
3. Copies the Ghostty config, shader, and Starship config into `~/.config`. Any existing file is backed up as `*.bak-<timestamp>` first.
4. Asks before replacing `~/.zshrc`. If you answer no, copy the pieces in by hand (see [zsh](#zsh) below).

Then open a new Ghostty window with **Cmd+N**.

---

## Ghostty

Config file: `~/.config/ghostty/config`. Reload it with **Cmd+Shift+,**.

| Setting | Value |
|---|---|
| Theme | `light:Catppuccin Latte,dark:Catppuccin Mocha`: follows the macOS appearance |
| Font | JetBrains Mono 14 (bundled with Ghostty, nothing to install) |
| Window | 95% opacity, blur 20, 12×10 padding, transparent titlebar, windows restored on relaunch |
| Cursor | Blinking bar plus a cursor-trail shader |
| Splits | Inactive splits dimmed to 85% |
| Behavior | Option works as Alt, copy on select, mouse hidden while typing, no confirm-on-close prompt |

### Keybindings

| Keys | Action |
|---|---|
| **Cmd+D** / **Cmd+Shift+D** | Split right / split down |
| **Cmd+Opt+Arrows** | Move between splits |
| **Cmd+Shift+Enter** | Zoom the current split (toggle) |
| **Cmd+Shift+T** | Reopen the last closed tab, split, or window |
| **Cmd+↑ / Cmd+↓** | Jump to the previous/next prompt (built in) |
| **Cmd+triple-click** | Select a whole command's output (built in) |
| **Opt+click** | Move the cursor to the click position on the prompt line (built in) |

### Cursor trail shader

`shaders/cursor_trail.glsl` draws a fading streak from the cursor's previous position to its new one, in the theme's cursor color.

- **Longer or shorter trail:** change `DURATION` (seconds) in the shader.
- **Stronger or fainter trail:** change `0.65` in the last line.
- **Turn it off:** delete the `custom-shader` line in the config.

If Ghostty shows a shader error, check that you're on Ghostty 1.2 or newer, because the cursor uniforms were added in 1.2.

### Useful Ghostty commands

On macOS the CLI is at `/Applications/Ghostty.app/Contents/MacOS/ghostty`. You can alias it with `alias ghostty=/Applications/Ghostty.app/Contents/MacOS/ghostty`.

```sh
ghostty +list-themes                   # preview hundreds of built-in themes live
ghostty +list-keybinds                 # every active shortcut
ghostty +show-config --default --docs  # every option, with docs
ghostty +validate-config               # check your config for errors
ghostty +boo                           # :)
```

### Dropdown (Quake-style) terminal, optional

This isn't enabled, because ``Cmd+` `` clashes with macOS's switch-windows shortcut. To add it on another key, put these lines in the config:

```
keybind = global:ctrl+grave_accent=toggle_quick_terminal
quick-terminal-position = top
```

Global shortcuts need Accessibility permission: **System Settings → Privacy & Security → Accessibility → Ghostty**. Restart Ghostty after granting it.

---

## zsh

See [`zsh/zshrc.example`](zsh/zshrc.example) for the full file. Here's what each part does.

### Prompt: Starship

- `ZSH_THEME=""` stops Oh My Zsh from drawing its own prompt.
- `eval "$(starship init zsh)"` goes at the **very end** of `.zshrc`.
- The config is Starship's `catppuccin-powerline` preset. Other styles:

  ```sh
  starship preset --list
  starship preset plain-text-symbols -o ~/.config/starship.toml   # no icons
  ```

### Plugins

```zsh
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)
```

- **zsh-autosuggestions:** gray suggestions from your history as you type. Press **→** to accept.
- **zsh-syntax-highlighting:** commands turn green when valid and red when not.

### Tools

| Tool | Usage |
|---|---|
| **fzf** | **Ctrl+R** fuzzy history search · **Ctrl+T** fuzzy file picker with a bat preview · **Opt+C** fuzzy `cd` with a tree preview |
| **zoxide** | `z proj` jumps to your most-visited folder matching "proj" · `zi` opens an interactive picker. It learns as you `cd`. |
| **eza** | `ls` with icons · `ll` long list with git status and relative times · `la` includes hidden files · `lt` tree (2 levels) |
| **bat** | `cat` with syntax highlighting (Catppuccin Mocha). Use `\cat` for the original. |
| **fastfetch** | System-info banner, shown only in the first shell of each Ghostty launch |

---

## Startup speed

Measured with `time zsh -i -c exit` on an M1 Pro.

| Before | After |
|---|---|
| ~1.5s | ~0.2s |

Where the time went and how each part was fixed:

| Part | Cost | Fix |
|---|---|---|
| `conda init` block | ~650ms | Lazy-loaded: a `conda()` function runs the real hook the first time you type `conda` |
| `nvm.sh` | ~400ms | The newest installed Node goes on `PATH` directly, and full nvm loads the first time you type `nvm` |
| Oh My Zsh (`compinit`) | ~350ms | Left as is |
| `pyenv init` | ~125ms | `--no-rehash` |

**Trade-offs**

- New shells don't auto-activate conda's `base` environment, so `python` is pyenv's version. Run `conda activate <env>` when you need conda.
- Don't run `conda init` again, because it re-adds the slow block.
- After installing a Python tool through pyenv, run `pyenv rehash` once if its command isn't found.
- Startup uses the *newest installed* Node version, not nvm's `default` alias.

To profile your own startup:

```sh
zsh -i -c 'zmodload zsh/zprof; source ~/.zshrc; zprof' | head -20
```

---

## Undo

- Every file `install.sh` replaced has a `*.bak-<timestamp>` copy next to it. Copy it back to restore.
- To remove the tools:

  ```sh
  brew uninstall starship fzf zoxide eza bat fastfetch
  ```

## Extras worth trying

These work best in Ghostty because they draw real images with the kitty graphics protocol:

- [yazi](https://yazi-rs.github.io): a terminal file manager with image and PDF previews
- [chafa](https://hpjansson.org/chafa/): `chafa photo.jpg`
- [btop](https://github.com/aristocratos/btop): a system monitor
- [presenterm](https://github.com/mfontanini/presenterm): Markdown slides with images
