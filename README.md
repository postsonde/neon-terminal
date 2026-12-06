# ⚡ Neon Terminal — 256-Color TUI & System Shell Suite 🎨
> **⚡ RAW INTERFACE // postsonde·**  
> *“In a world of synthetics, clean syntax is the only truth left.”*  
> Interactive 256-color terminal theming suite with live TUI preview, 18 luminous themes, and unified styling for **Bash**, **GNU Readline**, **`man`**, **`info`**, **`nano`**, **`ip`/`ss`**, **`dmesg`/`lsblk`**, **`fzf`**, **`ytfzf`**, and core system tools across **any Linux distribution** (Debian, MX Linux, Ubuntu, Arch, Fedora, etc. — desktop-agnostic).

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)
![TUI](https://img.shields.io/badge/TUI-000000?logo=gnubash&logoColor=BD93F9)
![Farbpalette](https://img.shields.io/badge/🎨-256_Colors-FF79C6?style=flat&labelColor=282A36) ❯ ![Lila](https://img.shields.io/badge/%20-%20-BD93F9) ⚡ ![Grün](https://img.shields.io/badge/%20-%20-50FA7B) λ ![Pink](https://img.shields.io/badge/%20-%20-FF79C6) ➜ ![Gelb](https://img.shields.io/badge/%20-%20-F1FA8C) $ ![Blau](https://img.shields.io/badge/%20-%20-8BE9FD) ▶

![Menu Demo](neon-terminal-suite.gif)

> ![Farbpalette](https://img.shields.io/badge/🎨-256_Colors-FF79C6?style=flat&labelColor=282A36) ❯ ![Lila](https://img.shields.io/badge/%20-%20-BD93F9) ⚡ ![Grün](https://img.shields.io/badge/%20-%20-50FA7B) λ ![Pink](https://img.shields.io/badge/%20-%20-FF79C6) ➜ ![Gelb](https://img.shields.io/badge/%20-%20-F1FA8C) $ ![Blau](https://img.shields.io/badge/%20-%20-8BE9FD) ▶ `man` pages, `info`, etc 

![Manpage Preview](manpage.gif)


---

## 🧠 Why This Script Exists

Communication is just noise until you decode the signal. By default, standard Linux terminal tools (`man`, `info`, `ip`, `ss`, `lsblk`, `dmesg`, `grep`, `diff`, `ls`, `nano`, and Bash tab-completion) emit flat monochrome output, while styling them manually means hunting down scattered dotfiles:

1. **`man`, `info` & `less` pages** lack visual hierarchy on dense documentation and log screens.
2. **System & network diagnostics** (`ip`, `ss`, `lsblk`, `dmesg`, `df`, `free`, `ps`, `ping`) output plain text instead of scannable color-coded signals.
3. **Bash Readline, `nano`, `fzf`, `ytfzf`, and CLI tools** rely on disconnected configurations that clash with your shell prompt.

**`postsonde-neon-terminal`** wires everything together in a single self-contained Bash script: **18 high-contrast 256-color neon themes**, real-time TUI preview, automatic `.bak` snapshots, optional `nala`/`apt` color-tool provisioning, and a global `neon-terminal` command for instant live switching.

---

## ✨ Features

* **Universal Bash & Linux Compatibility:** Built in pure Bash using standard ANSI 256-color escape sequences (`38;5;n` / `48;5;n`). Works on **any terminal emulator** (Konsole, Alacritty, Kitty, GNOME Terminal, xterm, tmux) and **any Linux distro** with Bash — not tied to KDE or MX Linux.
* **Interactive Live-Preview TUI:** Navigate through **18 neon themes** using arrow keys (`↑` / `↓` or `j` / `k`) while the UI frame and sample prompt update in real time.
* **Two-Line Block Prompt (`╭─` / `╰─`):** Eliminates line-wrapping glitches on deep directory paths, separates user/host/path colors, styles `PS2`/`PS4` prompts, shifts arrow color on non-zero exit codes (`196`), and lets you choose your prompt symbol (`❯`, `⚡`, `λ`, `➜`, `$`, `▶`).
* **Full System & CLI Colorization:**
  * **Docs & Pagers:** `man` (`LESS_TERMCAP`), GNU `info` (`~/.infokey`), and `less` (`--use-color`).
  * **System & Hardware (`util-linux` & `systemd`):** Enables `~/.config/terminal-colors.d/enable` (`dmesg`, `lsblk`, `findmnt`, `lscpu`, `lsmem`, `cal`, `hexdump`) and `SYSTEMD_COLORS=256` (`systemctl`, `journalctl`).
  * **Network & Processes:** `ip -color=auto`, `ss --color=auto`, `pstree -C age`, `watch --color`, `zgrep`, `diff`, and `grep`.
  * **Editor, Package Manager & Dev:** Configures `~/.nanorc` (neon bars, line numbers & syntax highlighting), `~/.apt.conf` (`APT::Color "1"`), `JQ_COLORS`, `GCC_COLORS`, `fzf`, `ytfzf`, and Readline tab-completion (`~/.inputrc` with hidden dotfiles muted until `.` is typed).
  * **Built-in `necho` Helper:** Print custom neon messages anytime via `necho "text"`, `necho -2 "accent"`, or `necho -ok "success"`.
* **Optional `nala`/`apt` Tool Installer:** Prompts to install `grc`, `tree`, `jq`, `fzf`, and `psmisc` (auto-wrapping `df`, `free`, `ps`, `ping`, `traceroute`, `dig` with `grc` when present, while working cleanly even if skipped).
* **Global `neon-terminal` Command:** Self-installs into `~/.local/bin/neon-terminal` with an auto-reload hook so switching themes updates your active shell session immediately.
* **Safe & Reversible:** Creates timestamped `.bak` backups before modifying existing configs and ships with `--status`, `--backup`, `--list`, and `--uninstall`.

---

## 🎨 Included Themes (18)

| # | Theme | Palette Highlights | # | Theme | Palette Highlights |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **01** | `cyberpunk` | Neon Pink, Electric Cyan & Yellow | **10** | `everforest` | Luminous Sage, Sand & Ice Cyan |
| **02** | `dracula` | Vivid Dracula Purple, Pink & Cyan | **11** | `rose-pine` | Sea Foam, Rose Gold & Hot Pink |
| **03** | `nord` | Frost Blue, Glacier Cyan & Pink | **12** | `kanagawa` | Wave Blue, Sakura Pink & Cyan |
| **04** | `gruvbox` | Copper Orange, Cream & Lime | **13** | `obsidian-ember` | Glowing Ember, Ivory & Cyan |
| **05** | `tokyo-night` | Sapphire Blue, Coral & Cyber Cyan | **14** | `matrix-terminal` | Phosphor Green, Turquoise & White |
| **06** | `catppuccin-mocha` | Neon Lavender, Peach & Ice Cyan | **15** | `one-dark` | Electric Sky Blue, Gold & Mint |
| **07** | `monokai-pro` | Ice Cyan, Amber Gold & Lime | **16** | `ayu-mirage` | Radiant Amber, Cyan & Pink |
| **08** | `solarized-dark` | Ocean Teal, Parchment & Magenta | **17** | `crimson-velvet` | Champagne Gold, Ivory & Cyan |
| **09** | `synthwave-84` | 80s Cyber Cyan, Magenta & Orange | **18** | `turkuaz` | Electric Turquoise & Neon Orange |

---

## 🚀 Quick Start

Open any Bash terminal on any Linux distribution and run:

### Option A: One-Liner (No Download Needed)

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/postsonde/neon-terminal/main/neon-terminal.sh)
```
*(Uses `bash <(...)` so the interactive arrow-key TUI, symbol selector, and optional `nala`/`apt` prompt work properly.)*

### Option B: Download & Run Locally

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)

```bash
curl -fsSLO https://raw.githubusercontent.com/postsonde/neon-terminal/main/neon-terminal.sh
chmod +x postsonde-neon-terminal.sh
./postsonde-neon-terminal.sh
```

### Final Step to Activate Immediately
1. Select your theme in the live TUI with **`↑` / `↓`** and press **`Enter`**.
2. Pick your preferred prompt symbol (**`1`–`6`**).
3. Optionally confirm installing `grc`, `tree`, `jq`, `fzf`, and `psmisc` via `nala`/`apt` (`[y/N]`).
4. Activate once in your current session:
   ```bash
   source ~/.bashrc
   ```
   *(From now on, simply run `neon-terminal` from anywhere to switch themes with automatic live reload.)*

---

## 🛠️ CLI Options & Maintenance

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)
```text
USAGE: neon-terminal [OPTION]

OPTIONS:
  (no option)       Interactive TUI with live color preview & cursor nav.
  -t, --theme NAME  Apply a specific theme directly (e.g. cyberpunk).
  -l, --list        List all 18 available neon themes.
  -s, --status      Check active theme, config files & supported tools.
  -b, --backup      Create a timestamped backup of all config files.
  -u, --uninstall   Remove neon theme files & restore original configs.
  -h, --help        Show this help message and exit.
```

### Examples

* ![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B) **Open the live theme switcher anywhere:**
  ```bash
  neon-terminal
  ```
* ![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B) **Apply a specific theme directly without opening the TUI:**
  ```bash
  neon-terminal --theme turkuaz
  ```
* ![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B) **Print neon-styled status messages in your own scripts or shell:**
  ```bash
  necho "Signal locked" && necho -2 "Secondary channel" && necho -ok "All systems green"
  ```
* !![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B) **Check active theme, hooks, and detected CLI tools:**
  ```bash
  neon-terminal --status
  ```
* ![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B) **Cleanly uninstall and restore your original configuration backups:**
  ```bash
  neon-terminal --uninstall
  ```

---

## 📢 Shoutout 🤙

* 👉 [hartan](https://github.com/har7an/) for inspiration

---

## 📄 License

* [![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)  **🄯** ![All Lights Returned](https://img.shields.io/badge/All%20Lights%20Returned-D4AF37) **©** [postsonde](https://postsonde.github.io)·

---

<p align="center"><code>Status: Active | postsonde.github.io | License: GNU GPLv3 | Simulated Gemini/Web Hybrid</code></p>
