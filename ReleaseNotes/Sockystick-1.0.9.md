# Sockystick 1.0.9

Sockystick 1.0.9 finds your LAN DNS server on networks that advertise IPv6 DNS, and stops browser connections from hanging when the remote SOCKS5 server can't be reached.

### What's New
- **LAN DNS Auto-Detection Fallback**: When macOS uses IPv6 DNS servers advertised by the router, the DHCP-assigned LAN resolver (e.g. Pi-hole) no longer appears in the system DNS configuration, and LAN DNS resolution silently turned itself off. Sockystick now falls back to the IPv4 DNS servers from the DHCP lease.
- **Upstream Connect Timeout**: The local bridge now gives up on the remote SOCKS5 server after 10 seconds and returns an error to the browser. Previously, a server that silently dropped the connection (for example a hostname that resolves to a CDN edge that doesn't serve the proxy port) left pages loading until the browser timed out.
