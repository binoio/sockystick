//
//  ProxyQRCodeView.swift
//  Sockystick
//
//  QR code of the proxy configuration for import into Shadowrocket on iOS.
//

import SwiftUI
import AppKit
import CoreImage
import CoreImage.CIFilterBuiltins

enum QRCodeRenderer {
    /// Renders `string` as a crisp black-on-white QR code image.
    static func image(for string: String, scale: CGFloat = 10) -> NSImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(string.utf8)
        filter.correctionLevel = "M"
        guard let output = filter.outputImage?
            .transformed(by: CGAffineTransform(scaleX: scale, y: scale)) else { return nil }
        let rep = NSCIImageRep(ciImage: output)
        let image = NSImage(size: rep.size)
        image.addRepresentation(rep)
        return image
    }
}

public struct ProxyQRCodeView: View {
    public let config: ProxyConfig
    @Environment(\.dismiss) private var dismiss

    public init(config: ProxyConfig) {
        self.config = config
    }

    public var body: some View {
        VStack(spacing: 14) {
            Text("Scan with Shadowrocket")
                .font(.headline)

            if let uri = config.shadowrocketURI(), let image = QRCodeRenderer.image(for: uri) {
                Image(nsImage: image)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: 240, height: 240)
                    .padding(12)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .accessibilityLabel("Shadowrocket proxy QR code")

                Text(config.serverString)
                    .font(.system(.body, design: .monospaced))

                if config.isLoopbackHost {
                    Label("\(config.host) only reaches this Mac. Use a LAN or public address for the proxy to work on your iPhone.",
                          systemImage: "exclamationmark.triangle")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if config.isAuthenticated && !config.username.isEmpty {
                    Text("This code contains your proxy password. Share it only with devices you trust.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                HStack {
                    Button("Copy Link") {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(uri, forType: .string)
                    }
                    Spacer()
                    Button("Done") { dismiss() }
                        .keyboardShortcut(.defaultAction)
                }
            } else {
                Text("Enter a valid host and port to generate a QR code.")
                    .foregroundStyle(.secondary)
                Button("Done") { dismiss() }
                    .keyboardShortcut(.defaultAction)
            }
        }
        .multilineTextAlignment(.center)
        .padding(20)
        .frame(width: 320)
    }
}
