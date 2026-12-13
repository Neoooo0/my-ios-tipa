//
//  iOS16EnvironmentCard.swift
//  Home screen status card: makes the capability source visible on iOS 16.1.2.
//

import SwiftUI

struct iOS16EnvironmentCard: View {
    private var isEN: Bool { LocalizationManager.isEnglish }
    private var osString: String {
        "\(UIDevice.current.systemName) \(UIDevice.current.systemVersion)"
    }
    private var unsandboxed: Bool { UnsandboxedContainerAccess.isActive }
    private var containerCount: Int {
        (try? fm.contentsOfDirectory(
            atPath: "/var/mobile/Containers/Data/Application"))?.count ?? 0
    }

    private var sourceText: String {
        if unsandboxed {
            return isEN ? "TrollStore · unsandboxed" : "TrollStore · 无沙盒直通"
        }
        if ProcessInfo.processInfo.operatingSystemVersion.majorVersion >= 26 {
            return isEN ? "worse_query · sandbox extension" : "worse_query · 沙盒扩展令牌"
        }
        return isEN ? "Sandboxed · self container only" : "普通沙盒 · 仅自身容器"
    }

    private var statusColor: Color {
        unsandboxed ? iOS16Appearance.statusGreen
                    : iOS16Appearance.statusOrange
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Image(systemName: unsandboxed ? "checkmark.shield.fill" : "lock.shield")
                    .foregroundStyle(statusColor)
                Text(isEN ? "Runtime Environment" : "运行环境")
                    .font(.headline)
                Spacer()
                Text(unsandboxed ? (isEN ? "READY" : "已就绪")
                                 : (isEN ? "LIMITED" : "受限"))
                    .font(.caption2.bold())
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(statusColor.opacity(0.16), in: Capsule())
                    .foregroundStyle(statusColor)
            }

            statusRow(title: isEN ? "System" : "系统", value: osString)
            statusRow(title: isEN ? "Access" : "授权来源", value: sourceText)
            statusRow(title: isEN ? "Containers" : "可见容器",
                      value: "\(containerCount)")
            statusRow(title: "App Group", value: group)

            if !unsandboxed {
                Text(isEN
                     ? "Install this build via TrollStore to enable cross-container access."
                     : "需经 TrollStore 安装本包才能启用跨容器访问。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: iOS16Appearance.cardRadius)
                .fill(Color(.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: iOS16Appearance.cardRadius)
                .stroke(statusColor.opacity(0.35), lineWidth: 1)
        )
        .padding(.horizontal, 2)
    }

    @ViewBuilder
    private func statusRow(title: String, value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(.caption).foregroundStyle(.secondary)
                .frame(width: 78, alignment: .leading)
            Text(value).font(.caption.monospaced()).foregroundStyle(.primary)
                .lineLimit(1).minimumScaleFactor(0.8)
            Spacer(minLength: 0)
        }
    }
}
