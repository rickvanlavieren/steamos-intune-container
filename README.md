# SteamOS Intune Container

An experimental, community project exploring Microsoft Intune and Edge in an Ubuntu Distrobox on SteamOS.

**Status: early planning. No installer, package, or release is available yet.** Do not rely on this project for access to work or school resources.

## Important limitations

- This is not a Microsoft or Valve product and is not supported by Microsoft.
- Microsoft does not list SteamOS or Distrobox containers as supported Intune enrollment environments. Consult [Microsoft's Linux enrollment requirements](https://learn.microsoft.com/en-us/intune/user-help/enrollment/enroll-linux).
- A successful sign-in or passkey setup does not establish that the SteamOS host is enrolled, compliant, or managed. Do not use this project to evade your organization's security policies.
- Distrobox integrates with host user resources and is not a strong security boundary. A container may access host files and services. Review access and obtain approval from your administrator before handling organizational data.
- For a supported setup, follow Microsoft's requirements and your organization's device policy.

## Planned scope

Provide a reproducible installation and setup guide, with clear prerequisites, verification, troubleshooting, and removal instructions. Downloads should come from official sources; credentials, logs, device IDs, and local configuration must never be published.

## Privacy and security

This repository is public. Do not post passwords, access tokens, account details, IP addresses, device identifiers, or unredacted logs in issues or pull requests. Report security issues privately rather than publishing sensitive details.

## License

MIT. Microsoft software has its own license terms and is not included in this repository.
## Browser for organizational access

For this experimental setup, use **Microsoft Edge from the same Distrobox container as Intune** when accessing organization-protected resources, including the Azure portal. The separate SteamOS/Flatpak Edge has its own profile and may not see the container identity broker or device registration. Sign in with your work or school account in the container browser.

This worked in one setup; it does not guarantee single sign-on, device compliance, or access for other users. Your organization may require additional authentication or a supported device.
