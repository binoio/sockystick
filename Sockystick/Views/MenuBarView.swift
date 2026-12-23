//
//  MenuBarView.swift
//  Sockystick
//
//  Standard macOS Menu Bar Extra dropdown menu content conforming to macOS HIG conventions.
//

import SwiftUI

public struct MenuBarView: View {
    @ObservedObject public var viewModel: ProxyStateViewModel
    @ObservedObject public var updaterViewModel: UpdaterViewModel
    public var openMainWindowAction: () -> Void
    public var openLogsWindowAction: (() -> Void)?

    public init(
        viewModel: ProxyStateViewModel,
        updaterViewModel: UpdaterViewModel,
        openMainWindowAction: @escaping () -> Void,
        openLogsWindowAction: (() -> Void)? = nil
    ) {
        self.viewModel = viewModel
        self.updaterViewModel = updaterViewModel
        self.openMainWindowAction = openMainWindowAction
        self.openLogsWindowAction = openLogsWindowAction
    }

    public var body: some View {
        // MARK: - Status & Active Config Header
        Text(viewModel.displayedStatusMessage)
            .disabled(true)

        if let iface = viewModel.activeInterface {
            let authStr = (viewModel.useAuthentication && !viewModel.proxyUsername.isEmpty) ? "\(viewModel.proxyUsername)@" : ""
            Button("Server: \(authStr)\(viewModel.proxyHost):\(viewModel.proxyPortString) (\(iface.name))") {}
                .disabled(true)
        }

        Divider()

        // MARK: - Proxy Toggle Action
        Button(viewModel.isProxyEnabled ? "Turn Off SOCKS5 Proxy" : "Turn On SOCKS5 Proxy") {
            viewModel.toggleProxy()
        }

        // MARK: - Interface Selector Submenu
        Menu("Target Interface") {
            ForEach(viewModel.availableInterfaces) { iface in
                Button(action: {
                    viewModel.selectInterface(iface)
                }) {
                    if iface.id == viewModel.activeInterface?.id {
                        Text("✓ \(iface.displayName)")
                    } else {
                        Text(iface.displayName)
                    }
                }
            }
        }

        Divider()

        // MARK: - Window & Preferences Actions
        Button("Open Sockystick…") {
            openMainWindowAction()
        }

        if let openLogs = openLogsWindowAction {
            Button("Diagnostic Logs…") {
                openLogs()
            }
        }

        Button("Settings…") {
            NSApp.activate(ignoringOtherApps: true)
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        }
        .keyboardShortcut(",", modifiers: .command)

        CheckForUpdatesView(viewModel: updaterViewModel)

        Divider()

        // MARK: - Quit Action
        Button("Quit Sockystick") {
            viewModel.disableProxyOnQuit()
            NSApplication.shared.terminate(nil)
        }
        .keyboardShortcut("q", modifiers: .command)
    }
}

// MARK: - Menu Bar Icon
enum MenuBarIcon {
    static let disconnected = makeSockImage(isReachable: false)
    static let connected = makeSockImage(isReachable: true)

    private static func makeSockImage(isReachable: Bool) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { _ in
            NSColor.black.setFill()

            // Follow the app icon's angled cuff, rounded heel and left-facing toe.
            let sock = NSBezierPath()
            sock.move(to: NSPoint(x: 9, y: 16.5))
            sock.line(to: NSPoint(x: 14.4, y: 15))
            sock.line(to: NSPoint(x: 12.7, y: 9.2))
            sock.curve(to: NSPoint(x: 12.3, y: 6), controlPoint1: NSPoint(x: 12.2, y: 7.7), controlPoint2: NSPoint(x: 13.3, y: 7))
            sock.curve(to: NSPoint(x: 8.2, y: 3.8), controlPoint1: NSPoint(x: 11.4, y: 5.1), controlPoint2: NSPoint(x: 9.4, y: 4.6))
            sock.line(to: NSPoint(x: 5, y: 1.8))
            sock.curve(to: NSPoint(x: 1.6, y: 4.9), controlPoint1: NSPoint(x: 1.9, y: 0.3), controlPoint2: NSPoint(x: 0.1, y: 2.9))
            sock.curve(to: NSPoint(x: 6.5, y: 9.4), controlPoint1: NSPoint(x: 2.7, y: 6.3), controlPoint2: NSPoint(x: 5.6, y: 7.9))
            sock.curve(to: NSPoint(x: 9, y: 16.5), controlPoint1: NSPoint(x: 7.5, y: 11), controlPoint2: NSPoint(x: 8.2, y: 14))
            sock.close()
            sock.fill()

            // Cut out bands from the cuff and foot to echo the app icon's stripes.
            NSGraphicsContext.saveGraphicsState()
            sock.addClip()
            let context = NSGraphicsContext.current?.cgContext
            context?.setBlendMode(.clear)
            let stripes = NSBezierPath()
            stripes.lineWidth = 1.25
            stripes.move(to: NSPoint(x: 7.5, y: 13.6))
            stripes.line(to: NSPoint(x: 14.5, y: 11.7))
            stripes.move(to: NSPoint(x: 3.4, y: 7.4))
            stripes.line(to: NSPoint(x: 7.7, y: 2.1))
            stripes.stroke()
            NSGraphicsContext.restoreGraphicsState()

            if isReachable {
                NSBezierPath(ovalIn: NSRect(x: 14.2, y: 3.5, width: 3.2, height: 3.2)).fill()
            }
            return true
        }
        image.isTemplate = true
        return image
    }
}
