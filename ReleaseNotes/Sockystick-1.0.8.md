# Sockystick 1.0.8

Sockystick 1.0.8 can hand your proxy configuration to Shadowrocket on iOS with a QR code, so your iPhone uses the same SOCKS5 server without retyping it.

### What's New
- **Shadowrocket QR Code**: A new **QR Code** button in the SOCKS5 Proxy Server section shows a QR code of the current host, port, and credentials in Shadowrocket's own `socks://` link format. Scan it from Shadowrocket's QR import to add the proxy. **Copy Link** puts the same link on the clipboard.
- **Loopback Warning**: The QR sheet warns when the host is `127.0.0.1` or `localhost`, since those addresses only reach the Mac and won't work from another device.
- **Credential Notice**: When authentication is on, the sheet notes that the QR code contains your proxy password.
