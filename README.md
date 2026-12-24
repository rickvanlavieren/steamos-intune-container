# SteamOS Intune Container

An experimental community project for trying Microsoft Intune and Edge in an Ubuntu 24.04 Distrobox on SteamOS. This repository contains scripts to create a separate container and install Microsoft packages inside it.

**This is not a Microsoft-supported enrollment setup.** Microsoft documents enrollment for Ubuntu Desktop with GNOME on physical or virtual machines and describes Linux enrollment for corporate-owned devices; SteamOS and Distrobox are not listed. A successful sign-in, device registration, token, or Azure access does not prove that the SteamOS host is managed or compliant. Do not bypass organizational policy. Ask your administrator for approval and guidance on a supported device.

## Safety boundaries

- The scripts do not install anything in the SteamOS base system. Packages are installed in the Ubuntu container.
- Distrobox shares host resources and is **not a strong security boundary**. Do not use this experiment for data that your organization requires to be accessed from a managed/compliant device.
- The container uses a separate home at `~/.local/share/distrobox/steam-intune-home`; existing containers and homes are not overwritten.
- Microsoft software is downloaded from `packages.microsoft.com` during installation. This repository contains no Microsoft binaries or user data.
- Sign in interactively yourself. Do not give an AI passwords, tokens, cookies, device IDs, or unredacted logs.
- The host's Edge Flatpak has a separate profile. For this experiment, use Edge **inside the same container** as Intune.

## Quick start

Use Desktop Mode and run these commands from the repository directory. The scripts are intended for x86_64 and Ubuntu 24.04 in a new Distrobox.

```bash
bash scripts/create-container.sh
distrobox enter --name steam-intune -- sudo -A bash -s < scripts/install-intune.sh
```

Before opening Seahorse, configure the container-local Secret Service as described in [docs/INSTALLATION.md](docs/INSTALLATION.md); otherwise the shared session bus may connect to the host keyring. Then use Seahorse (`distrobox enter --name steam-intune -- seahorse`) to create an **encrypted** keyring named `login`, set it as default, and unlock it. Do not use an empty password. As the regular container user, activate the timer and launch Intune:

```bash
distrobox enter --name steam-intune -- bash -s < scripts/enable-agent-timer.sh
distrobox enter --name steam-intune -- intune-portal
```

Full setup, limitations, and removal instructions: [docs/INSTALLATION.md](docs/INSTALLATION.md). Reusable instructions for an AI agent: [docs/AI_DEPLOYMENT.md](docs/AI_DEPLOYMENT.md).

Want links to open in container Edge by default? This is optional and applies to **all** web links. See the installation guide before changing the default browser.

## Reporting issues

Do not share passwords, tokens, cookies, device IDs, IP addresses, or unredacted broker/systemd logs. Do not remove registration or container data until you understand what will be lost. Report security issues privately, not in a public issue.

## License

MIT for this repository's contents. Microsoft software is subject to its own license terms and is not included.
