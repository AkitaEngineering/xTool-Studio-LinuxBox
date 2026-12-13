#!/usr/bin/env bash
# Copyright (c) 2026 Akita Engineering
# SPDX-License-Identifier: GPL-3.0-only

# The desktop ID stays compatible with Distrobox exports and existing pins.
desktop_paths(){
    local data_home="${XDG_DATA_HOME:-}" config_home="${XDG_CONFIG_HOME:-}"
    [[ "$data_home" = /* ]] || data_home="$HOME/.local/share"
    [[ "$config_home" = /* ]] || config_home="$HOME/.config"
    data_home="${data_home%/}"
    config_home="${config_home%/}"
    DESKTOP_DIR="$data_home/applications"
    DESKTOP_FILE="$DESKTOP_DIR/$1.desktop"
    TRAY_DIR="$data_home/xtool-studio-linuxbox/$1"
    TRAY_FILE="$config_home/autostart/$1-tray.desktop"
}

plasma_session(){
    case ":${XDG_CURRENT_DESKTOP:-}:" in
        *:KDE:*) return 0 ;;
        *) return 1 ;;
    esac
}

desktop_refresh(){
    local cache_builder status=0
    if [ -d "$DESKTOP_DIR" ] && command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database "$DESKTOP_DIR" || status=1
    fi
    if plasma_session && [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
        for cache_builder in kbuildsycoca6 kbuildsycoca5; do
            if command -v "$cache_builder" >/dev/null 2>&1; then
                "$cache_builder" || status=1
                break
            fi
        done
    fi
    return "$status"
}

desktop_tray_python(){
    TRAY_PYTHON=/usr/bin/python3
    if [ "$HOST_OS" = FreeBSD ]; then
        TRAY_PYTHON=/usr/local/bin/python3
    fi
    "$TRAY_PYTHON" -c 'from PyQt6 import QtCore, QtDBus, QtWidgets' >/dev/null 2>&1
}

desktop_value(){
    local value="$1"
    value="${value//\\/\\\\}"
    printf '%s' "$value"
}

desktop_exec_arg(){
    local value="$1"
    value="${value//\\/\\\\}"
    value="${value//\"/\\\"}"
    value="${value//\`/\\\`}"
    value="${value//\$/\\\$}"
    value="${value//%/%%}"
    printf '"%s"' "$(desktop_value "$value")"
}

desktop_install_menu(){
    local exported_file="$1" name="$2" entry line
    mkdir -p "$DESKTOP_DIR" "$TRAY_DIR" || return 1
    install -m 0644 "$SCRIPT_DIR/site/assets/linuxbox-penguin.png" "$TRAY_DIR/icon.png" || return 1
    entry=$(mktemp "$DESKTOP_DIR/.xtool-desktop.XXXXXX") || return 1
    if ! (
        while IFS= read -r line || [ -n "$line" ]; do
            case "$line" in
                Name=*) printf 'Name=%s\n' "$name" ;;
                Icon=*) printf 'Icon=%s\n' "$(desktop_value "$TRAY_DIR/icon.png")" ;;
                Exec=/run/host/*) printf 'Exec=/%s\n' "${line#Exec=/run/host/}" ;;
                *) printf '%s\n' "$line" ;;
            esac || exit 1
        done < "$exported_file"
    ) > "$entry" || ! chmod 0644 "$entry" || ! mv -f "$entry" "$DESKTOP_FILE"; then
        rm -f -- "$entry"
        return 1
    fi
    if [[ ! "$exported_file" -ef "$DESKTOP_FILE" ]]; then
        rm -f -- "$exported_file"
    fi
}

desktop_install_tray(){
    local name="$1" entry argument
    shift
    mkdir -p "${TRAY_FILE%/*}" || return 1
    install -m 0644 "$SCRIPT_DIR/scripts/xtool-studio-tray.py" "$TRAY_DIR/tray.py" || return 1
    entry=$(mktemp "${TRAY_FILE%/*}/.xtool-tray.XXXXXX") || return 1
    if ! (
        printf '%s\n' '[Desktop Entry]' 'Type=Application' 'OnlyShowIn=KDE;' 'Terminal=false'
        printf 'Name=%s Tray\n' "$name"
        printf 'Icon=%s\n' "$(desktop_value "$TRAY_DIR/icon.png")"
        printf 'Exec=%s' "$(desktop_exec_arg "$TRAY_PYTHON")"
        for argument in "$TRAY_DIR/tray.py" "$name" "$@"; do
            printf ' '
            desktop_exec_arg "$argument"
        done
        printf '\n'
    ) > "$entry" || ! chmod 0644 "$entry" || ! mv -f "$entry" "$TRAY_FILE"; then
        rm -f -- "$entry"
        return 1
    fi
    if plasma_session && [ -n "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
        nohup "$TRAY_PYTHON" "$TRAY_DIR/tray.py" "$name" "$@" </dev/null >>"$LOG_DIR/tray.log" 2>&1 &
    fi
}
