//
//  ProxyConfigTests.swift
//  SockystickTests
//

import XCTest
@testable import Sockystick

final class ProxyConfigTests: XCTestCase {
    func testProxyConfigDefaults() {
        let config = ProxyConfig()
        XCTAssertEqual(config.host, "127.0.0.1")
        XCTAssertEqual(config.port, 1080)
        XCTAssertFalse(config.isEnabled)
        XCTAssertEqual(config.serverString, "127.0.0.1:1080")
    }

    func testProxyConfigServerStringEmptyHost() {
        let config = ProxyConfig(host: "", port: 1080, isEnabled: false)
        XCTAssertEqual(config.serverString, "None")
    }

    func testProxyConfigCustomHostPort() {
        let config = ProxyConfig(host: "10.0.0.5", port: 8080, isEnabled: true)
        XCTAssertEqual(config.serverString, "10.0.0.5:8080")
        XCTAssertTrue(config.isEnabled)
    }

    /// Decodes the unpadded base64url payload of a Shadowrocket `socks://` link.
    private func decodedPayload(_ uri: String?) -> String? {
        guard let uri, uri.hasPrefix("socks://"), uri.hasSuffix("?udp=1&method=auto") else { return nil }
        var b64 = String(uri.dropFirst("socks://".count).dropLast("?udp=1&method=auto".count))
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        XCTAssertFalse(b64.contains("="), "Shadowrocket exports without padding")
        b64 += String(repeating: "=", count: (4 - b64.count % 4) % 4)
        return Data(base64Encoded: b64).flatMap { String(data: $0, encoding: .utf8) }
    }

    func testShadowrocketURIMatchesShadowrocketExport() {
        // Same shape as a link exported by Shadowrocket itself (dummy credentials).
        let config = ProxyConfig(host: "192.168.7.202", port: 1080, isAuthenticated: true,
                                 username: "user", password: "pass")
        XCTAssertEqual(config.shadowrocketURI(),
                       "socks://dXNlcjpwYXNzQDE5Mi4xNjguNy4yMDI6MTA4MA?udp=1&method=auto")
    }

    func testShadowrocketURIWithoutAuth() {
        let config = ProxyConfig(host: "10.0.0.5", port: 1080)
        XCTAssertEqual(decodedPayload(config.shadowrocketURI()), "10.0.0.5:1080")
    }

    func testShadowrocketURIIgnoresCredentialsWhenAuthDisabled() {
        let config = ProxyConfig(host: "10.0.0.5", port: 1080, isAuthenticated: false,
                                 username: "user", password: "secret")
        XCTAssertEqual(decodedPayload(config.shadowrocketURI()), "10.0.0.5:1080")
    }

    func testShadowrocketURIIsURLSafe() {
        let config = ProxyConfig(host: "proxy.example.com", port: 1081, isAuthenticated: true,
                                 username: "u", password: "??>>~~")
        let uri = config.shadowrocketURI() ?? ""
        XCTAssertFalse(uri.dropFirst("socks://".count).contains("/"))
        XCTAssertFalse(uri.contains("+"))
        XCTAssertEqual(decodedPayload(uri), "u:??>>~~@proxy.example.com:1081")
    }

    func testShadowrocketURIBracketsIPv6() {
        let config = ProxyConfig(host: "fd00::1", port: 1080)
        XCTAssertEqual(decodedPayload(config.shadowrocketURI()), "[fd00::1]:1080")
    }

    func testShadowrocketURIInvalidConfig() {
        XCTAssertNil(ProxyConfig(host: "", port: 1080).shadowrocketURI())
        XCTAssertNil(ProxyConfig(host: "10.0.0.5", port: 0).shadowrocketURI())
    }

    func testLoopbackDetection() {
        XCTAssertTrue(ProxyConfig(host: "127.0.0.1").isLoopbackHost)
        XCTAssertTrue(ProxyConfig(host: "localhost").isLoopbackHost)
        XCTAssertFalse(ProxyConfig(host: "192.168.1.10").isLoopbackHost)
    }
}
