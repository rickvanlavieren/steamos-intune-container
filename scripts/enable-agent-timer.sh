#!/usr/bin/env bash
set -Eeuo pipefail

die() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

[[ -n "${CONTAINER_ID:-}" || -f /.dockerenv || -f /run/.containerenv ]] ||
    die "This script may only run inside the container."
[[ $EUID -ne 0 ]] || die "Run this as the regular container user, not as root."
command -v systemctl >/dev/null 2>&1 || die "systemctl is not available in the container."

systemctl --user cat intune-agent.timer >/dev/null ||
    die "The intune-agent.timer unit is unavailable. Is intune-portal installed?"

# In the tested Distrobox, graphical-session.target was inactive, so also
# attach the timer to the container user's default target.
systemctl --user add-wants default.target intune-agent.timer
systemctl --user daemon-reload
systemctl --user start intune-agent.timer
systemctl --user is-active --quiet intune-agent.timer ||
    die "intune-agent.timer is not active; check the user systemd status."

printf "intune-agent.timer is active and linked to this container's default.target.\n"
