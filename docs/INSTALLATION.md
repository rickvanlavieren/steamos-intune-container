# Installation and management

These instructions set up a separate Ubuntu 24.04 Distrobox for an **experimental** Intune and Edge trial. SteamOS/Distrobox is not a Microsoft-supported enrollment environment. The scripts do not change the SteamOS base system, but Distrobox shares files, sockets, and other host resources and is not a strong security boundary.

Microsoft currently lists Ubuntu Desktop 24.04/26.04 with GNOME on physical/Hyper-V machines with x86-64, and describes Linux enrollment for corporate-owned devices. A SteamOS container does not meet that supported configuration. Ask your organization for approval and use a supported device if required by policy. Do not use this project to bypass access policies.

## Before you start

- Switch to **Desktop Mode**; the terminal and graphical-app steps are intended for it.
- Check that the device is x86_64, `distrobox` is available, and sufficient storage is available. The creation script checks architecture, existing container/home names, and free space, then asks for confirmation.
- Do not use `sudo` on the host. Do not install system packages on SteamOS or disable its read-only base.
- The container is named `steam-intune` and uses the separate host directory `~/.local/share/distrobox/steam-intune-home`. If a container or directory with that name already exists, the script stops without overwriting it.
- The Intune installation script supports only Ubuntu 24.04 `amd64`. It adds Microsoft APT sources inside the container and installs Intune, Edge, and Seahorse from official package sources.

## Install

Run these commands from the repository directory:

```bash
bash scripts/create-container.sh
distrobox enter --name steam-intune -- sudo -A bash -s < scripts/install-intune.sh
```

The first command asks for explicit approval and creates only the new container. The second streams the script into the container; `sudo -A` requests container-root privileges if needed. Do not approve a prompt originating from the SteamOS host. Stop if the distribution, architecture, or existing container is unexpected.

### Container-local keyring and sign-in

The container shares session resources with SteamOS. GNOME Keyring must therefore provide the Secret Service **inside the container**; do not use or replace the host keyring. The installation code does not configure this isolation yet. In the tested setup, a container-local Secret Service configuration was required, along with a private control directory owned by the container user with mode `0700`.

**Stop here** if you cannot verify that Secret Service is running inside the container. Do not launch Seahorse as a test: without this check it could use the shared host keyring. Do not ask an AI to guess D-Bus or keyring configuration.

Once the container-local Secret Service is configured and verified:

1. Start the keyring manager in the container: `distrobox enter --name steam-intune -- seahorse`.
2. Create an encrypted keyring named exactly `login`, set it as the default, and unlock it. Use a real password; do not save passwords or recovery secrets in this repository.
3. Start the Intune app in the container: `distrobox enter --name steam-intune -- intune-portal`.
4. Complete the organization sign-in yourself. For organization websites, use Microsoft Edge from **the same container**: `distrobox enter --name steam-intune -- microsoft-edge`. The host/Flatpak browser does not share the container identity and broker.
5. If you need to register a passkey, you may need a full browser rather than an embedded sign-in window. A registered passkey does not prove compliance.

Do not give the AI agent your password or tokens; enter them yourself in the interactive window. Do not continue if your organization does not allow SteamOS/Distrobox.

### Optional: set container Edge as the default browser in Desktop Mode

This changes the browser choice for your **SteamOS user account**. Afterward, ordinary links from other desktop apps will also open in Edge inside `steam-intune`, not just work/Azure links. The container must exist and be available. This does not change the Gaming Mode browser setting or make the device compliant. Only do this if you want that behavior.

On the **SteamOS host**, create a desktop launcher that forwards URLs to the container browser. Run this as your regular user, not with `sudo`:

```bash
ENTER_BIN="$(command -v distrobox-enter)" || {
    echo "distrobox-enter was not found" >&2
    exit 1
}
mkdir -p "$HOME/.local/share/applications"
cat >"$HOME/.local/share/applications/steam-intune-edge.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Microsoft Edge (Intune container)
Comment=Microsoft Edge launched in the steam-intune Distrobox
Exec=$ENTER_BIN --name steam-intune -- microsoft-edge %U
Icon=web-browser
Terminal=false
Categories=Network;WebBrowser;
MimeType=text/html;x-scheme-handler/http;x-scheme-handler/https;
StartupNotify=true
EOF
```

In Desktop Mode, open **System Settings → Applications → Default Applications → Web Browser** and select **Microsoft Edge (Intune container)**. The entry may appear after you reopen System Settings. Keep your existing host browser selected if you do not want all desktop links to use the container.

Test by opening an HTTP or HTTPS link from another desktop app and checking that Edge starts in the `steam-intune` container. Also verify that your work profile is still in the container browser. To revert, select your previous browser in the same settings page. Only then, optionally remove the launcher:

```bash
rm "$HOME/.local/share/applications/steam-intune-edge.desktop"
```

### Intune agent timer

In the tested Distrobox, `graphical-session.target` was inactive even though the agent timer depended on it. This script also adds the timer to the **container user's** `default.target`:

```bash
distrobox enter --name steam-intune -- bash -s < scripts/enable-agent-timer.sh
distrobox enter --name steam-intune -- systemctl --user status intune-agent.timer --no-pager
```

This is a container-specific workaround, not a guarantee of persistent authentication, compliance, or access. The script reports an error if the user systemd manager or timer is unavailable; do not hide the error by running it as root or on the host.

## Verify

- `distrobox list` shows the container.
- Launch `intune-portal` and `microsoft-edge` using the commands above; both should start from the `steam-intune` container.
- Check the timer with the `systemctl --user status` command above. An active timer does not prove enrollment or compliance.
- Registration state and a primary refresh token in `dsreg --status` may help with diagnosis. Do not publish the full output; it can contain identifying data. Neither value proves compliance or access.
- Verify organizational access and compliance separately with your IT administrator. Do not claim that the SteamOS host is managed based on a container sign-in.

## Troubleshooting

- **`4kv4v` after successful Microsoft authentication:** in the tested broker, the token could not be written to Secret Service. Verify that Secret Service is container-local and that Seahorse has an encrypted keyring named exactly `login`, set as default, and unlocked. Do not use an empty keyring or copy tokens.
- **Keyring startup/permission error:** in the test environment, the GNOME Keyring control directory had incompatible permissions. Use only a private directory owned by the container user with mode `0700` and a container-local Secret Service configuration. Do not modify or replace the SteamOS host keyring. Ask for help if you do not know which container-local setting to change.
- **Agent timer stops:** first verify that `systemctl --user` is connected to the user manager in the container and that the timer is active. The workaround links `intune-agent.timer` to the container user's `default.target`; it has not been demonstrated to fix repeated authentication problems.
- Never share full `dsreg --status` output, journal/broker logs, tokens, cookies, IP addresses, or device IDs when asking for help. Redact carefully and contact your IT administrator for access or policy errors.

## Remove

Purging Intune also removes local registration data. If you want to do that, run this inside the container:

```bash
distrobox enter --name steam-intune -- sudo -A apt-get purge intune-portal
```

Then remove the container if you are sure you no longer need it:

```bash
distrobox rm steam-intune
```

The custom home intentionally remains at `~/.local/share/distrobox/steam-intune-home`; it may contain keyrings, account configuration, or other data. Review it and back up anything you want to keep before cleaning it up manually. Do not delete a directory based on an AI's assumption. Removing the container does not automatically remove this separate home.

## References

- [Microsoft: Get the Intune app for Linux](https://learn.microsoft.com/en-us/intune/user-help/company-portal/intune-app-linux)
- [Microsoft: Enroll a Linux device in Intune](https://learn.microsoft.com/en-us/intune/user-help/enrollment/enroll-linux)
- [Microsoft: Linux software repository](https://learn.microsoft.com/en-us/linux/packages)
- [Distrobox: Create a container](https://distrobox.it/usage/distrobox-create/)
- [Microsoft's sample installer](https://github.com/microsoft/shell-intune-samples/tree/master/Linux/Intune%20Installer)
