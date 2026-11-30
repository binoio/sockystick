//
//  ProxyConfig.swift
//  Sockystick
//

import Foundation

public struct ProxyConfig: Equatable, Codable {
    public var host: String
    public var port: Int
    public var isEnabled: Bool
    public var isAuthenticated: Bool
    public var username: String
    public var password: String

    public init(
        host: String = "127.0.0.1",
        port: Int = 1080,
        isEnabled: Bool = false,
        isAuthenticated: Bool = false,
        username: String = "",
        password: String = ""
    ) {
        self.host = host
        self.port = port
        self.isEnabled = isEnabled
        self.isAuthenticated = isAuthenticated
        self.username = username
        self.password = password
    }

    public var serverString: String {
        guard !host.isEmpty else { return "None" }
        if isAuthenticated && !username.isEmpty {
            return "\(username)@\(host):\(port)"
        }
        return "\(host):\(port)"
    }

    /// True when the host only makes sense on this Mac (loopback), so a
    /// scanned copy on another device would not reach the proxy.
    public var isLoopbackHost: Bool {
        let h = host.trimmingCharacters(in: .whitespaces).lowercased()
        return h == "localhost" || h == "::1" || h.hasPrefix("127.")
    }

    /// Share link Shadowrocket imports from a QR code, matching its own export:
    /// `socks://<base64url("user:pass@host:port")>?udp=1&method=auto`
    /// (`base64url("host:port")` without authentication), unpadded.
    public func shadowrocketURI() -> String? {
        let trimmedHost = host.trimmingCharacters(in: .whitespaces)
        guard !trimmedHost.isEmpty, (1...65535).contains(port) else { return nil }

        let hostPart = trimmedHost.contains(":") && !trimmedHost.hasPrefix("[")
            ? "[\(trimmedHost)]" : trimmedHost
        let credentials = isAuthenticated && !username.isEmpty ? "\(username):\(password)@" : ""

        let payload = Data("\(credentials)\(hostPart):\(port)".utf8).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        return "socks://\(payload)?udp=1&method=auto"
    }
}
