# Sockystick

A macOS GUI Dock and Menu Bar app for quickly toggling SOCKS5 proxy configurations on active network interfaces.

![Sockystick Icon](docs/images/icon.svg)

## Features

- **One-Click Proxy Toggle**: Easily enable or disable SOCKS5 proxy state on active default or selected network interfaces (`Wi-Fi`, `Ethernet`).
- **Dock & Menu Bar Modes**: Control proxy settings from the status item popover or the main desktop window.
- **LAN DNS Resolution**: Resolves hostnames on your LAN DNS server (e.g. Pi-hole) before forwarding, so split-horizon names reach LAN vhosts instead of WAN addresses when the remote proxy's resolver disagrees. The LAN DNS server is auto-detected from the system DNS configuration or the DHCP lease. Falls back to remote resolution on failure. Configurable in **Settings → General**.
- **Shadowrocket QR Code**: Show a QR code of the current proxy configuration that Shadowrocket on iOS can scan to add the same SOCKS5 server.
- **Auto-Detection**: Automatically identifies your active default network device (e.g. `en0`) and maps it to the system network setup service.
- **Sparkle 2 Updates**: Integrated automatic software updates signed with EdDSA keys.
- **Developer ID & Notarization**: Native macOS app built with Swift and SwiftUI, signed with Apple Developer ID.

## Requirements

- macOS 13.0 (Ventura) or later
- Xcode 15.0+ to build from source

## Developer Workflow

```bash
# Build Debug configuration
zsh Scripts/build.sh

# Run Debug app
zsh Scripts/run.sh

# Run cross-platform repository checks
zsh Scripts/check.sh

# Run native macOS test suite
zsh Scripts/test.sh

# Run unit and UI test suite
zsh Scripts/test.sh --ui

# Render icon assets
xcrun swift Scripts/generate_icon.swift
```

GitHub Actions runs the cross-platform repository checks on Linux. Run the native Xcode test suite locally on macOS before releasing.

## Release Workflow

```bash
# Build, sign, notarize, generate Sparkle appcast, and publish release
zsh Scripts/release.sh
```

## License

MIT License. Copyright © 2026 Michael Bino.
