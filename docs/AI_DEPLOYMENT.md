# AI deployment instructions

Copy the prompt below into an AI agent that has terminal access in Desktop Mode. It asks the AI to follow this repository's instructions while keeping container creation, software installation, and organization sign-in visible and confirmed.

## Prompt to give the AI

```text
Help me deploy this repository as an experimental Microsoft Intune + Edge
trial in a separate Ubuntu 24.04 Distrobox on SteamOS. First read README.md
and docs/INSTALLATION.md, and inspect any scripts you will run.

Safety rules:
- Microsoft does not support SteamOS/Distrobox as an Intune enrollment
  environment. Microsoft's supported guidance lists Ubuntu Desktop/GNOME and
  corporate-owned devices. Never claim that the SteamOS host is enrolled,
  managed, or compliant. Do not bypass organization policy; stop if my
  organization does not allow this or requires a supported device.
- Do not modify the SteamOS base: no sudo on the host, no rpm-ostree, no
  disabling read-only mode, and no host package installation.
- Distrobox shares host resources and is not a strong security boundary. The
  container has a separate home. Do not use or overwrite an existing
  container, home, keyring, or user data.
- Before creating a container or installing packages, explain the change and
  ask me for explicit approval. Inspect the script contents first.
- Do not change the default browser automatically. If I explicitly ask, explain
  that all desktop web links will open Edge in the container and follow the
  optional instructions in docs/INSTALLATION.md.
- Let me enter passwords, passkeys, and MFA myself in the interactive
  browser/app. Do not ask for them or read/copy tokens, cookies, or secrets.
- Do not share or commit account details, device IDs, IP addresses, or
  unredacted dsreg, broker, or systemd logs.

Procedure:
1. Read-only checks: confirm I am in Desktop Mode, the host is x86_64,
   distrobox exists, how much free space is available, and whether the
   'steam-intune' name or ~/.local/share/distrobox/steam-intune-home already
   exists. If architecture, tooling, storage, or existing data is a problem,
   stop and report it; do not delete or overwrite anything.
2. If I approve and the checks pass, run `bash scripts/create-container.sh`
   from the repository root. The script asks for confirmation again.
3. Read `scripts/install-intune.sh` before running it. Run it only inside the
   new container with:
   `distrobox enter --name steam-intune -- sudo -A bash -s < scripts/install-intune.sh`
   The secure sudo prompt is only for root inside the container. Stop if the
   prompt is not container-local or the installation would do something
   unexpected.
4. The container shares session resources with SteamOS. The installation
   code does not yet configure the container-local Secret Service. Do not
   start Seahorse until you have confirmed that Secret Service is container-
   local; otherwise the host keyring could be affected. Do not guess D-Bus or
   keyring configuration: stop if container-local Secret Service cannot be
   verified. Once it is safely configured, have me open Seahorse and create
   and unlock an encrypted default keyring named exactly `login`. Do not use
   an empty password or save the secret. Then start `intune-portal` in the
   container and let me sign in interactively.
5. If the user systemd manager is available, inspect and, after my approval,
   run `scripts/enable-agent-timer.sh` inside the container:
   `distrobox enter --name steam-intune -- bash -s < scripts/enable-agent-timer.sh`
   Stop and report errors; do not fall back to root or the host.
6. Start Edge for organization resources from the same container:
   `distrobox enter --name steam-intune -- microsoft-edge`
   Verify only that the container, app/browser, and timer start. A successful
   sign-in, status line, or token is not proof of compliance.
7. Finish by reporting what changed, any redacted errors, and the removal
   instructions in docs/INSTALLATION.md. The separate home may contain
   keyring/account data; do not remove it automatically.

If any step behaves unexpectedly, stop before attempting a repair. Ask me a
focused question.
```

## User responsibility

An AI can prepare the container and packages, but the user must decide whether the experiment is permitted and enter all sign-in details personally. The user should also confirm with their IT administrator whether organization resources and device policy allow this unsupported setup.
