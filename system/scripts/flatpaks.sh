#!/usr/bin/env bash
# pre-packages: install missing flatpaks with visible progress and retries.
# mise's own flatpak step prints nothing while it downloads, so a slow Flathub looks like
# a hang, and one network timeout aborts the bootstrap. The list stays in config.toml
# ("flatpak-user:..."); mise then finds these already installed. Safe to re-run.
set -euo pipefail
[[ -z "${DOTFILES_CHECK:-}" ]] || exit 0   # set by .github/check.sh

flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

missing() {
    mise bootstrap packages status --json | jq -r '."flatpak-user".packages[]?
        | select(.desired_state == "present" and .state != "installed") | .package'
}

tries=5
for ((i = 1; i <= tries; i++)); do
    list="$(missing)"
    [[ -n "$list" ]] || exit 0
    mapfile -t apps <<<"$list"
    echo "flatpaks: installing ${#apps[@]} (attempt $i of $tries). Flathub can be slow; this may be several GB."
    if flatpak install --user -y flathub "${apps[@]}"; then exit 0; fi
    ((i == tries)) || { echo "flatpaks: interrupted, retrying (finished downloads are kept)"; sleep $((i * 5)); }
done
echo "flatpaks: still failing after $tries attempts. Run 'mise bootstrap' again to carry on from here." >&2
exit 1
