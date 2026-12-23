//
//  StatusBadgeView.swift
//  Sockystick
//

import SwiftUI

public struct StatusBadgeView: View {
    let status: ProxyStateViewModel.ConnectionStatus

    private var color: Color {
        switch status {
        case .disabled: return .gray
        case .checking, .failed: return .orange
        case .reachable: return .green
        }
    }

    public var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .shadow(color: color.opacity(0.6), radius: 4)
            
            Text(status.label)
                .font(.system(size: 11, weight: .bold, design: .rounded))
                .foregroundColor(status == .disabled ? .secondary : color)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .background(
            Capsule()
                .fill(color.opacity(0.15))
        )
        .overlay(
            Capsule()
                .strokeBorder(color.opacity(0.3), lineWidth: 1)
        )
    }
}
