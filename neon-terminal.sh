#!/usr/bin/env bash
# ==============================================================================
# RAW INTERFACE // postsonde
# Project:  Neon Terminal 256-Color Suite (Debian / MX Linux / Ubuntu)
# Author:   postsonde.github.io
# License:  GNU GPLv3
# ==============================================================================
set -euo pipefail

# Default Dracula UI Palette (24-bit TrueColor, dynamically updated in TUI)
PURPLE='\033[38;2;189;147;249m'
PINK='\033[38;2;255;121;198m'
CYAN='\033[38;2;139;233;253m'
GREEN='\033[38;2;80;250;123m'
YELLOW='\033[38;2;241;250;140m'
RED='\033[38;2;255;85;85m'
COMMENT='\033[38;2;98;114;164m'
BOLD='\033[1m'
NC='\033[0m'

info()  { echo -e "${CYAN}[>]${NC} $1"; }
ok()    { echo -e "${GREEN}[✓]${NC} $1"; }
warn()  { echo -e "${YELLOW}[!]${NC} $1"; }
error() { echo -e "${RED}[✗]${NC} $1" >&2; }

# Target configuration files
THEME_FILE="$HOME/.terminal_theme.sh"
BASHRC_FILE="$HOME/.bashrc"
INFOKEY_FILE="$HOME/.infokey"
INPUTRC_FILE="$HOME/.inputrc"
BACKUP_DIR="$HOME/.postsonde-neon-backups"

# ==============================================================================
# SEGMENT 2: BANNER & HELP
# ==============================================================================
show_banner() {
    local MODE="${1:-SETUP}"
    local B_COL="${2:-$PURPLE}"
    local TITLE="NEON TERMINAL  ::  256-COLOR SUITE :: ${MODE}"
    echo -e "${B_COL}${BOLD}"
    printf "  ⚡ RAW INTERFACE // postsonde·\n"
    printf "  ╭──────────────────────────────────────────────────────╮\n"
    printf "  │  %-52s│\n" "$TITLE"
    printf "  ╰──────────────────────────────────────────────────────╯\n"
    echo -e "${NC}"
}

show_help() {
    show_banner "HELP"
    echo -e "${BOLD}USAGE:${NC} ./postsonde-neon-terminal.sh ${CYAN}[OPTION]${NC}"
    echo
    echo -e "${BOLD}OPTIONS:${NC}"
    echo -e "  ${GREEN}${BOLD}(no option)${NC}       ${GREEN}Interactive TUI with live color preview & cursor nav.${NC}"
    echo -e "  ${CYAN}${BOLD}-t, --theme NAME${NC}  ${CYAN}Apply a specific theme directly (e.g. cyberpunk).${NC}"
    echo -e "  ${CYAN}${BOLD}-l, --list${NC}        ${CYAN}List all 18 available neon themes.${NC}"
    echo -e "  ${CYAN}${BOLD}-s, --status${NC}      ${CYAN}Check active theme, config files & supported tools.${NC}"
    echo -e "  ${CYAN}${BOLD}-b, --backup${NC}      ${CYAN}Create a timestamped backup of all config files.${NC}"
    echo -e "  ${YELLOW}${BOLD}-u, --uninstall${NC}   ${YELLOW}Remove neon theme files & restore original configs.${NC}"
    echo -e "  ${PURPLE}${BOLD}-h, --help${NC}        ${PURPLE}Show this help message and exit.${NC}"
    echo
    echo -e "${BOLD}EXAMPLES:${NC}"
    echo -e "  ${GREEN}./postsonde-neon-terminal.sh${NC}                  ${COMMENT}# Launch live preview TUI${NC}"
    echo -e "  ${CYAN}./postsonde-neon-terminal.sh --theme turkuaz${NC}  ${COMMENT}# Direct install 'turkuaz'${NC}"
    echo -e "  ${YELLOW}./postsonde-neon-terminal.sh --uninstall${NC}      ${COMMENT}# Clean removal${NC}"
    echo
}

# ==============================================================================
# SEGMENT 3: STATUS & BACKUP
# ==============================================================================
run_status() {
    show_banner "STATUS"
    echo -e "${PINK}${BOLD}  ╭─ TERMINAL SUITE & CONFIG STATUS ─────────────────────╮${NC}"

    if [[ -f "$THEME_FILE" ]]; then
        ACTIVE_T=$(grep "^# THEME_NAME=" "$THEME_FILE" | cut -d= -f2 || echo "unknown")
        echo -e "  ${PINK}│${NC} Active Theme:      ${GREEN}${BOLD}${ACTIVE_T}${NC}"
    else
        echo -e "  ${PINK}│${NC} Active Theme:      ${YELLOW}none installed${NC}"
    fi

    if grep -q "POSTSONDE NEON TERMINAL START" "$BASHRC_FILE" 2>/dev/null; then
        echo -e "  ${PINK}│${NC} ~/.bashrc Hook:    ${GREEN}injected & active${NC}"
    else
        echo -e "  ${PINK}│${NC} ~/.bashrc Hook:    ${RED}missing${NC}"
    fi

    for cfg in "$INFOKEY_FILE" "$INPUTRC_FILE"; do
        base_name=$(basename "$cfg")
        if [[ -f "$cfg" ]] && grep -q "POSTSONDE NEON" "$cfg" 2>/dev/null; then
            echo -e "  ${PINK}│${NC} ~/.${base_name#.}:       ${GREEN}configured${NC}"
        else
            echo -e "  ${PINK}│${NC} ~/.${base_name#.}:       ${YELLOW}not configured${NC}"
        fi
    done

    echo -e "  ${PINK}├──────────────────────────────────────────────────────┤${NC}"
    for tool in man info fzf ytfzf grep diff ip; do
        if command -v "$tool" >/dev/null 2>&1; then
            echo -e "  ${PINK}│${NC} Tool ${BOLD}${tool}${NC}:        ${GREEN}available${NC}"
        else
            echo -e "  ${PINK}│${NC} Tool ${BOLD}${tool}${NC}:        ${COMMENT}not installed${NC}"
        fi
    done

    echo -e "${PINK}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}"
    echo
}

run_backup() {
    show_banner "BACKUP"
    local STAMP
    STAMP=$(date +%Y%m%d_%H%M%S)
    local TARGET_DIR="${BACKUP_DIR}/backup_${STAMP}"
    mkdir -p "$TARGET_DIR"

    local COPIED=0
    for file in "$BASHRC_FILE" "$INFOKEY_FILE" "$INPUTRC_FILE" "$THEME_FILE"; do
        if [[ -f "$file" ]]; then
            cp "$file" "${TARGET_DIR}/$(basename "$file")"
            COPIED=$((COPIED + 1))
        fi
    done

    if [[ $COPIED -gt 0 ]]; then
        ok "Backed up ${BOLD}${COPIED}${NC} file(s) to: ${CYAN}${TARGET_DIR}${NC}"
    else
        warn "No existing configuration files found to back up."
    fi
    echo
}
# ==============================================================================
# SEGMENT 4: 18 NEON THEME PALETTES & PARSER
# Format: "PRIMARY|SECONDARY|ACCENT|BAR_FG|BAR_BG|HOST|INFO_MAIN|INFO_ACC|DESC"
# ==============================================================================
THEME_NAMES=(
    "cyberpunk" "dracula" "nord" "gruvbox" "tokyo-night" "catppuccin-mocha"
    "monokai-pro" "solarized-dark" "synthwave-84" "everforest" "rose-pine"
    "kanagawa" "obsidian-ember" "matrix-terminal" "one-dark" "ayu-mirage"
    "crimson-velvet" "turkuaz"
)

declare -A THEMES=(
    ["cyberpunk"]="201|51|226|226|93|46|magenta|cyan|Neon Pink, Electric Cyan & Yellow"
    ["dracula"]="141|212|228|231|54|51|magenta|cyan|Vivid Dracula Purple, Pink & Cyan"
    ["nord"]="75|87|222|17|87|213|cyan|blue|Frost Blue, Glacier Cyan & Pink"
    ["gruvbox"]="208|223|226|235|208|154|yellow|green|Copper Orange, Cream & Lime"
    ["tokyo-night"]="69|204|226|231|54|51|blue|magenta|Sapphire Blue, Coral & Cyber Cyan"
    ["catppuccin-mocha"]="183|216|228|235|183|87|magenta|cyan|Neon Lavender, Peach & Ice Cyan"
    ["monokai-pro"]="81|214|198|235|214|154|cyan|yellow|Ice Cyan, Amber Gold & Lime"
    ["solarized-dark"]="44|230|214|23|230|201|cyan|yellow|Ocean Teal, Parchment & Magenta"
    ["synthwave-84"]="51|201|226|226|90|214|magenta|cyan|80s Cyber Cyan, Magenta & Orange"
    ["everforest"]="114|223|214|22|223|87|green|yellow|Luminous Sage, Sand & Ice Cyan"
    ["rose-pine"]="116|217|228|53|217|205|cyan|magenta|Sea Foam, Rose Gold & Hot Pink"
    ["kanagawa"]="75|211|221|17|211|87|blue|magenta|Wave Blue, Sakura Pink & Cyan"
    ["obsidian-ember"]="208|230|196|52|226|51|red|yellow|Glowing Ember, Ivory & Cyan"
    ["matrix-terminal"]="46|50|51|22|46|255|green|cyan|Phosphor Green, Turquoise & White"
    ["one-dark"]="75|221|176|17|221|84|blue|yellow|Electric Sky Blue, Gold & Mint"
    ["ayu-mirage"]="214|87|226|17|214|201|yellow|cyan|Radiant Amber, Cyan & Pink"
    ["crimson-velvet"]="222|230|197|52|222|51|red|yellow|Champagne Gold, Ivory & Cyan"
    ["turkuaz"]="44|208|226|231|23|214|cyan|yellow|Electric Turquoise & Neon Orange"
)

load_theme_vars() {
    local t_name="$1"
    local raw="${THEMES[$t_name]}"
    IFS='|' read -r T_PRI T_SEC T_ACC T_BAR_FG T_BAR_BG T_HOST T_INFO_M T_INFO_A T_DESC <<< "$raw"
    C_PRI="\033[1;38;5;${T_PRI}m"
    C_SEC="\033[1;38;5;${T_SEC}m"
    C_ACC="\033[1;38;5;${T_ACC}m"
    C_HOST="\033[1;38;5;${T_HOST}m"
    C_BAR="\033[1;38;5;${T_BAR_FG};48;5;${T_BAR_BG}m"
}

list_themes() {
    show_banner "THEMES"
    echo -e "${PINK}${BOLD}  ╭─ AVAILABLE NEON THEMES (18) ─────────────────────────╮${NC}"
    for i in "${!THEME_NAMES[@]}"; do
        local name="${THEME_NAMES[$i]}"
        load_theme_vars "$name"
        printf "  ${PINK}│${NC} %2d. ${C_PRI}%-18s${NC} ${COMMENT}│${NC} %s\n" "$((i + 1))" "$name" "$T_DESC"
    done
    echo -e "${PINK}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}"
    echo
}

# ==============================================================================
# SEGMENT 5: INTERACTIVE TUI WITH LIVE COLOR PREVIEW
# ==============================================================================
select_theme_tui() {
    local selected=0
    local total=${#THEME_NAMES[@]}
    local key=""

    tput civis 2>/dev/null || true
    trap 'tput cnorm 2>/dev/null || true' RETURN

    while true; do
        local current_name="${THEME_NAMES[$selected]}"
        load_theme_vars "$current_name"

        printf "\033[H\033[2J"
        show_banner "LIVE PREVIEW" "$C_PRI"

        echo -e "${C_PRI}${BOLD}  ╭─ SELECT THEME [↑/↓ NAVIGATE • ENTER APPLY • Q QUIT] ─╮${NC}"
        for ((i = 0; i < total; i += 2)); do
            local n1="${THEME_NAMES[$i]}"
            local m1="  "
            [[ $i -eq $selected ]] && m1="${C_ACC}❯ ${NC}"
            local col1="${COMMENT}"
            [[ $i -eq $selected ]] && col1="${C_PRI}${BOLD}"

            local col2_str=""
            if ((i + 1 < total)); then
                local n2="${THEME_NAMES[$((i + 1))]}"
                local m2="  "
                [[ $((i + 1)) -eq $selected ]] && m2="${C_ACC}❯ ${NC}"
                local col2="${COMMENT}"
                [[ $((i + 1)) -eq $selected ]] && col2="${C_PRI}${BOLD}"
                col2_str=$(printf "%b%-20s%b" "${m2}${col2}" "$n2" "${NC}")
            else
                col2_str=$(printf "%-22s" "")
            fi

            printf "  ${C_PRI}│${NC} %b%-20s%b  %b ${C_PRI}│${NC}\n" "${m1}${col1}" "$n1" "${NC}" "$col2_str"
        done

        echo -e "${C_PRI}  ├─ LIVE THEME PREVIEW: ${C_ACC}${current_name^^}${C_PRI} ─────────────────────────┤${NC}"
        printf "  ${C_PRI}│${NC}  %-52s${C_PRI}│${NC}\n" "$T_DESC"
        echo -e "  ${C_PRI}│${NC}  Prompt:  ${C_PRI}${USER}${C_ACC}@${C_HOST}${HOSTNAME%%.*}${NC}:${C_SEC}~/projects ${C_ACC}❯${NC} ls -la"
        echo -e "  ${C_PRI}│${NC}  Manpage: ${C_PRI}SYNOPSIS${NC}   ${C_SEC}--use-color${NC}   ${C_BAR} Manual page ls(1) ${NC}"
        echo -e "  ${C_PRI}│${NC}  Files:   ${C_PRI}Documents/${NC}  ${C_SEC}script.sh*${NC}  ${C_ACC}archive.zip${NC}"
        echo -e "${C_PRI}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}"

        IFS= read -rsn1 key
        if [[ "$key" == $'\x1b' ]]; then
            read -rsn2 -t 0.1 key || true
            case "$key" in
                '[A'|'[D') selected=$(( (selected - 1 + total) % total )) ;;
                '[B'|'[C') selected=$(( (selected + 1) % total )) ;;
                '') tput cnorm 2>/dev/null || true; return 1 ;;
            esac
        elif [[ "$key" == "k" || "$key" == "K" ]]; then
            selected=$(( (selected - 1 + total) % total ))
        elif [[ "$key" == "j" || "$key" == "J" ]]; then
            selected=$(( (selected + 1) % total ))
        elif [[ "$key" == "" ]]; then
            tput cnorm 2>/dev/null || true
            CHOSEN_THEME="$current_name"
            return 0
        elif [[ "$key" == "q" || "$key" == "Q" ]]; then
            tput cnorm 2>/dev/null || true
            return 1
        fi
    done
}

# ==============================================================================
# SEGMENT 6: INSTALLATION & UNINSTALLATION
# ==============================================================================
backup_if_unmanaged() {
    local target="$1"
    if [[ -f "$target" ]] && ! grep -q "POSTSONDE NEON" "$target" 2>/dev/null; then
        local bak="${target}.bak.$(date +%Y%m%d%H%M%S)"
        cp "$target" "$bak"
        info "Backup created: ${COMMENT}${bak}${NC}"
    fi
}

cat << 'EOF' > /tmp/seg6_update.txt
install_optional_color_tools() {
    local tools=("grc" "tree" "jq" "fzf" "psmisc")
    local missing=()
    for pkg in "${tools[@]}"; do
        dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed" || missing+=("$pkg")
    done
    if [[ ${#missing[@]} -gt 0 ]]; then
        echo
        warn "Optional color tools missing: ${BOLD}${missing[*]}${NC}"
        read -rp "  Install via nala/apt for full system colorization? [y/N]: " INST_TOOLS
        if [[ "$INST_TOOLS" =~ ^[Yy]$ ]]; then
            if command -v nala >/dev/null 2>&1; then
                sudo nala update && sudo nala install -y "${missing[@]}"
            elif command -v apt >/dev/null 2>&1; then
                sudo apt update && sudo apt install -y "${missing[@]}"
            else
                warn "Neither 'nala' nor 'apt' found. Continuing without optional packages."
            fi
        fi
    fi
}

apply_theme_files() {
    local t_name="$1"
    local p_sym="${PROMPT_SYM:-❯}"
    load_theme_vars "$t_name"

    clear
    show_banner "INSTALLING" "$C_PRI"
    info "Applying neon theme: ${C_PRI}${BOLD}${t_name}${NC} (${T_DESC})"
    install_optional_color_tools

    backup_if_unmanaged "$BASHRC_FILE"
    backup_if_unmanaged "$INFOKEY_FILE"
    backup_if_unmanaged "$INPUTRC_FILE"
    backup_if_unmanaged "$HOME/.nanorc"

    cat << EOT > "$THEME_FILE"
# POSTSONDE NEON TERMINAL MODULE
# THEME_NAME=${t_name}
export COLORFGBG="15;0"
export SYSTEMD_COLORS=256
export SYSTEMD_LESS="FRXMK"
export MANROFFOPT="-c"
export LESS='-R --use-color -Dd+r\$Du+b\$'
export LESS_TERMCAP_mb=\$'\e[1;38;5;${T_HOST}m'
export LESS_TERMCAP_md=\$'\e[1;38;5;${T_PRI}m'
export LESS_TERMCAP_me=\$'\e[0m'
export LESS_TERMCAP_se=\$'\e[0m'
export LESS_TERMCAP_so=\$'\e[1;38;5;${T_BAR_FG};48;5;${T_BAR_BG}m'
export LESS_TERMCAP_ue=\$'\e[0m'
export LESS_TERMCAP_us=\$'\e[1;38;5;${T_SEC}m'
export LS_COLORS="di=1;38;5;${T_PRI}:ex=1;38;5;${T_SEC}:ln=1;38;5;${T_ACC}:so=1;38;5;${T_BAR_FG};48;5;${T_BAR_BG}:*.sh=1;38;5;${T_SEC}:*.py=1;38;5;${T_SEC}:*.tar=1;38;5;${T_HOST}:*.zip=1;38;5;${T_HOST}:*.gz=1;38;5;${T_HOST}"
export FZF_DEFAULT_OPTS="--height 45% --layout=reverse --border=rounded --margin=0,1 --info=inline --color='bg+:#1a1b26,fg+:${T_BAR_FG},hl:${T_PRI},hl+:${T_SEC},border:${T_PRI},pointer:${T_PRI},prompt:${T_SEC},info:${T_ACC},marker:${T_HOST}'"
export YTFZF_ENABLE_FZF_DEFAULT_OPTS=1
export YTFZF_CHECK_VARS_EXISTS=1
export GREP_COLORS="ms=1;38;5;${T_BAR_FG};48;5;${T_BAR_BG}:mc=1;38;5;${T_PRI}:sl=:cx=:fn=1;38;5;${T_PRI}:ln=1;38;5;${T_SEC}:bn=1;38;5;${T_HOST}:se=1;38;5;${T_BAR_BG}"
export JQ_COLORS="1;35:0;36:0;32:0;33:1;37:1;35:1;36"
export GCC_COLORS="error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01"
export APT_CONFIG="\$HOME/.apt.conf"
EOF
install_optional_color_tools() {
    local tools=("grc" "tree" "jq" "fzf" "psmisc")
    local missing=()
    for pkg in "${tools[@]}"; do
        dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed" || missing+=("$pkg")
    done
    if [[ ${#missing[@]} -gt 0 ]]; then
        echo
        warn "Optional color tools missing: ${BOLD}${missing[*]}${NC}"
        read -rp "  Install via nala/apt for full system colorization? [y/N]: " INST_TOOLS
        if [[ "$INST_TOOLS" =~ ^[Yy]$ ]]; then
            if command -v nala >/dev/null 2>&1; then
                sudo nala update && sudo nala install -y "${missing[@]}"
            elif command -v apt >/dev/null 2>&1; then
                sudo apt update && sudo apt install -y "${missing[@]}"
            else
                warn "Neither 'nala' nor 'apt' found. Continuing without optional packages."
            fi
        fi
    fi
}

apply_theme_files() {
    local t_name="$1"
    local p_sym="${PROMPT_SYM:-❯}"
    load_theme_vars "$t_name"

    clear
    show_banner "INSTALLING" "$C_PRI"
    info "Applying neon theme: ${C_PRI}${BOLD}${t_name}${NC} (${T_DESC})"
    install_optional_color_tools

    backup_if_unmanaged "$BASHRC_FILE"
    backup_if_unmanaged "$INFOKEY_FILE"
    backup_if_unmanaged "$INPUTRC_FILE"
    backup_if_unmanaged "$HOME/.nanorc"

    cat << EOT > "$THEME_FILE"
# POSTSONDE NEON TERMINAL MODULE
# THEME_NAME=${t_name}
export COLORFGBG="15;0"
export SYSTEMD_COLORS=256
export SYSTEMD_LESS="FRXMK"
export MANROFFOPT="-c"
export LESS='-R --use-color -Dd+r\$Du+b\$'
export LESS_TERMCAP_mb=\$'\e[1;38;5;${T_HOST}m'
export LESS_TERMCAP_md=\$'\e[1;38;5;${T_PRI}m'
export LESS_TERMCAP_me=\$'\e[0m'
export LESS_TERMCAP_se=\$'\e[0m'
export LESS_TERMCAP_so=\$'\e[1;38;5;${T_BAR_FG};48;5;${T_BAR_BG}m'
export LESS_TERMCAP_ue=\$'\e[0m'
export LESS_TERMCAP_us=\$'\e[1;38;5;${T_SEC}m'
export LS_COLORS="di=1;38;5;${T_PRI}:ex=1;38;5;${T_SEC}:ln=1;38;5;${T_ACC}:so=1;38;5;${T_BAR_FG};48;5;${T_BAR_BG}:*.sh=1;38;5;${T_SEC}:*.py=1;38;5;${T_SEC}:*.tar=1;38;5;${T_HOST}:*.zip=1;38;5;${T_HOST}:*.gz=1;38;5;${T_HOST}"
export FZF_DEFAULT_OPTS="--height 45% --layout=reverse --border=rounded --margin=0,1 --info=inline --color='bg+:#1a1b26,fg+:${T_BAR_FG},hl:${T_PRI},hl+:${T_SEC},border:${T_PRI},pointer:${T_PRI},prompt:${T_SEC},info:${T_ACC},marker:${T_HOST}'"
export YTFZF_ENABLE_FZF_DEFAULT_OPTS=1
export YTFZF_CHECK_VARS_EXISTS=1
export GREP_COLORS="ms=1;38;5;${T_BAR_FG};48;5;${T_BAR_BG}:mc=1;38;5;${T_PRI}:sl=:cx=:fn=1;38;5;${T_PRI}:ln=1;38;5;${T_SEC}:bn=1;38;5;${T_HOST}:se=1;38;5;${T_BAR_BG}"
export JQ_COLORS="1;35:0;36:0;32:0;33:1;37:1;35:1;36"
export GCC_COLORS="error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01"
export APT_CONFIG="\$HOME/.apt.conf"
alias grep='grep --color=auto'
alias egrep='egrep --color=auto'
alias fgrep='fgrep --color=auto'
alias zgrep='zgrep --color=auto'
alias diff='diff --color=auto'
alias ip='ip -color=auto'
alias ss='ss --color=auto'
alias watch='watch --color'
alias pstree='pstree -C age'
alias neon-terminal='~/.local/bin/neon-terminal && source ~/.bashrc'

if command -v grc >/dev/null 2>&1; then
    alias df='grc df -h'
    alias free='grc free -h'
    alias ps='grc ps'
    alias ping='grc ping'
    alias traceroute='grc traceroute'
    alias dig='grc dig'
else
    alias df='df -h'
    alias free='free -h'
fi

necho() { case "\$1" in -2) shift; echo -e "\e[1;38;5;${T_SEC}m\$*\e[0m";; -ok) shift; echo -e "\e[1;38;5;${T_HOST}m\$*\e[0m";; *) echo -e "\e[1;38;5;${T_PRI}m\$*\e[0m";; esac; }

export PS2="\[\e[1;38;5;${T_PRI}m\]╰─❯\[\e[0m\] "
export PS4="\[\e[1;38;5;${T_ACC}m\]+ \${BASH_SOURCE##*/}:\${LINENO}: \[\e[0m\]"

__postsonde_neon_prompt() {
    local exit_code=\$?
    local arrow_color="${T_ACC}"
    [ \$exit_code -ne 0 ] && arrow_color="196"
    PS1="\[\e[1;38;5;${T_PRI}m\]╭─\[\e[0m\] \[\e[1;38;5;${T_PRI}m\]\u\[\e[1;38;5;${T_ACC}m\]@\[\e[1;38;5;${T_HOST}m\]\h\[\e[0m\]:\[\e[1;38;5;${T_SEC}m\]\w\n\[\e[1;38;5;${T_PRI}m\]╰─\[\e[1;38;5;\${arrow_color}m\]${p_sym}\[\e[0m\] "
}
PROMPT_COMMAND=__postsonde_neon_prompt
EOT
    ok "Generated ${THEME_FILE}."

    cat << EOT > "$INFOKEY_FILE"
# POSTSONDE NEON TERMINAL (GNU info)
#var
link-style=${T_INFO_M},bold
active-link-style=yellow,bgmagenta,bold
match-style=${T_INFO_A},underline,bold
EOT
    cat << EOT > "$INPUTRC_FILE"
# POSTSONDE NEON TERMINAL (Bash Readline)
\$include /etc/inputrc
set colored-stats on
set colored-completion-prefix on
set completion-prefix-display-length 0
set match-hidden-files off
EOT
    mkdir -p "$HOME/.config/terminal-colors.d"
    touch "$HOME/.config/terminal-colors.d/enable"

    cat << EOT > "$HOME/.apt.conf"
// POSTSONDE NEON TERMINAL (apt colors)
APT::Color "1";
EOT
    cat << EOT > "$HOME/.nanorc"
# POSTSONDE NEON TERMINAL (nano editor)
set titlecolor bold,brightwhite,magenta
set statuscolor bold,brightwhite,cyan
set numbercolor brightcyan
set selectedcolor brightwhite,magenta
set keycolor brightcyan
set functioncolor brightmagenta
set linenumbers
include "/usr/share/nano/*.nanorc"
EOT
    touch "$BASHRC_FILE"
    sed -i '/# >>> POSTSONDE NEON TERMINAL START >>>/,/# <<< POSTSONDE NEON TERMINAL END <<</d' "$BASHRC_FILE"
    cat << EOT >> "$BASHRC_FILE"
# >>> POSTSONDE NEON TERMINAL START >>>
export PATH="\$HOME/.local/bin:\$PATH"
[ -f "\$HOME/.terminal_theme.sh" ] && source "\$HOME/.terminal_theme.sh"
# <<< POSTSONDE NEON TERMINAL END <<<
EOT
    mkdir -p "$HOME/.local/bin"
    if [[ "$(readlink -f "${BASH_SOURCE[0]}")" != "$HOME/.local/bin/neon-terminal" ]]; then
        cp "$(readlink -f "${BASH_SOURCE[0]}")" "$HOME/.local/bin/neon-terminal"
        chmod +x "$HOME/.local/bin/neon-terminal"
    fi
    echo -e "\n${C_PRI}${BOLD}  ╭─ THEME INSTALLATION COMPLETE ────────────────────────╮${NC}"
    echo -e "${C_PRI}  │${NC}  Active Theme: ${C_ACC}${BOLD}${t_name}${NC} (${p_sym}) | Run: ${CYAN}neon-terminal${NC}    ${C_PRI}│${NC}"
    echo -e "${C_PRI}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}\n"
}
run_uninstall() {
    show_banner "UNINSTALL" "$YELLOW"
    echo -e "${YELLOW}${BOLD}  ╭─ UNINSTALL NEON TERMINAL SUITE ──────────────────────╮${NC}"
    echo -e "${YELLOW}  │${NC} Removes ~/.terminal_theme.sh, neon-terminal & hooks  ${YELLOW}│${NC}"
    echo -e "${YELLOW}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}\n"

    read -rp "Proceed with removal? [y/N]: " CONFIRM
    [[ ! "$CONFIRM" =~ ^[Yy]$ ]] && { info "Uninstall aborted."; exit 0; }

    rm -f "$THEME_FILE" "$HOME/.local/bin/neon-terminal"
    rm -f "$HOME/.apt.conf" "$HOME/.config/terminal-colors.d/enable"
    [[ -f "$BASHRC_FILE" ]] && sed -i '/# >>> POSTSONDE NEON TERMINAL START >>>/,/# <<< POSTSONDE NEON TERMINAL END <<</d' "$BASHRC_FILE"

    for cfg in "$INFOKEY_FILE" "$INPUTRC_FILE"; do
        if [[ -f "$cfg" ]] && grep -q "POSTSONDE NEON" "$cfg" 2>/dev/null; then
            rm -f "$cfg"
            latest_bak=$(ls -1t "${cfg}.bak."* 2>/dev/null | head -n1 || true)
            [[ -n "$latest_bak" ]] && mv "$latest_bak" "$cfg" && ok "Restored: ${latest_bak}"
        fi
    done
    ok "Uninstall complete. Run: ${CYAN}source ~/.bashrc${NC}\n"
}

# ==============================================================================
# SEGMENT 7: CLI ROUTER
# ==============================================================================
CHOSEN_THEME=""
PROMPT_SYM="❯"
case "${1:-}" in
    -h|--help) show_help ;;
    -l|--list) list_themes ;;
    -s|--status) run_status ;;
    -b|--backup) run_backup ;;
    -u|--uninstall) run_uninstall ;;
    -t|--theme)
        REQ_THEME="${2:-}"
        [[ -z "$REQ_THEME" || -z "${THEMES[$REQ_THEME]:-}" ]] && { error "Invalid theme: '${REQ_THEME}'"; exit 1; }
        apply_theme_files "$REQ_THEME"
        ;;
    "")
        if select_theme_tui; then
            echo -e "\n${C_PRI}${BOLD}  ╭─ SELECT PROMPT SYMBOL ─────────────────────────────╮${NC}"
            echo -e "${C_PRI}  │${NC}  1) ${C_ACC}❯${NC}  Arrow (Default)    4) ${C_ACC}➜${NC}  Heavy Arrow     ${C_PRI}│${NC}"
            echo -e "${C_PRI}  │${NC}  2) ${C_ACC}⚡${NC} Lightning          5) ${C_ACC}\$${NC}  Classic Dollar  ${C_PRI}│${NC}"
            echo -e "${C_PRI}  │${NC}  3) ${C_ACC}λ${NC}  Lambda             6) ${C_ACC}▶${NC}  Play Triangle   ${C_PRI}│${NC}"
            echo -e "${C_PRI}${BOLD}  ╰──────────────────────────────────────────────────────╯${NC}"
            read -rp "  Choose symbol [1-6, Enter=1]: " SYM_CHOICE
            case "${SYM_CHOICE:-1}" in
                2) PROMPT_SYM="⚡" ;;
                3) PROMPT_SYM="λ" ;;
                4) PROMPT_SYM="➜" ;;
                5) PROMPT_SYM="\\\$" ;;
                6) PROMPT_SYM="▶" ;;
                *) PROMPT_SYM="❯" ;;
            esac
            apply_theme_files "$CHOSEN_THEME"
        else
            clear && info "Selection cancelled. No changes were made."
        fi
        ;;
    *) error "Unknown option: $1"; echo "Run 'neon-terminal --help' for usage."; exit 1 ;;
esac
