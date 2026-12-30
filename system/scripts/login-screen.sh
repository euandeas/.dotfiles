#!/usr/bin/env bash
# final: my one difference from Kansora's DMS defaults, automatic login, then copy the
# theme, wallpaper and settings to the login screen. Safe to re-run.
set -euo pipefail
[[ -z "${DOTFILES_CHECK:-}" ]] || exit 0   # set by .github/check.sh

config="${XDG_CONFIG_HOME:-$HOME/.config}"
settings="$config/dms/settings.json"

# These used to be links into this repo. Drop dead ones, then let Kansora fill in its own.
for f in "$settings" "$config/niri/local.kdl"; do
    if [[ -L "$f" && ! -e "$f" ]]; then rm "$f"; fi
done
[[ -e "$settings" && -e "$config/niri/local.kdl" ]] || kansora-dots apply

if ! jq -e '.greeterAutoLogin == true' "$settings" >/dev/null; then
    new="$(jq '.greeterAutoLogin = true' "$settings")"
    printf '%s\n' "$new" > "$settings"
    echo "dms: automatic login on"
fi
DMS_PRIVESC=sudo dms-greeter sync -y
