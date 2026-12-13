//
//  iOS16SymbolCompat.swift
//  iOS 16.1.2 SF Symbols compatibility + runtime tuning + crash logger.
//

import Foundation
import UIKit
import Darwin

// MARK: - Safe SF Symbols resolution

private let symbolLock = NSLock()
private var symbolCache: [String: String] = [:]

/// Resolve a symbol name to one that actually exists in the running OS's
/// SF Symbols set. iOS 16 ships SF Symbols 4; the project uses symbols from
/// SF Symbols 5/6/7 (iOS 17/18/26), which produce
/// "No symbol named ... found in system symbol set" and can crash when a
/// nil symbol image is forced into a view hierarchy.
///
/// iOS 26/27: passes through unchanged (no visual change from upstream).
nonisolated func safeSymbol(_ name: String) -> String {
    if name.isEmpty { return "questionmark.circle" }
    symbolLock.lock()
    if let cached = symbolCache[name] {
        symbolLock.unlock()
        return cached
    }
    symbolLock.unlock()

    let resolved: String
    if UIImage(systemName: name) != nil {
        resolved = name
    } else if let fb = iOS16SymbolFallback.map[name],
              UIImage(systemName: fb) != nil {
        resolved = fb
    } else {
        // "questionmark.circle" has existed since SF Symbols 1 (iOS 13).
        resolved = "questionmark.circle"
    }
    symbolLock.lock()
    symbolCache[name] = resolved
    symbolLock.unlock()
    return resolved
}

enum iOS16SymbolFallback {
    /// Preferred iOS 16 (SF Symbols 4) equivalents, chosen from symbols already
    /// used elsewhere in this project so they are known to render on 16.1.2.
    static let map: [String: String] = [
        "arrow.counterclockwise.shield.fill": "arrow.counterclockwise",
        "apple.terminal": "doc.plaintext",
        "flask": "sparkles",
        "flask.fill": "sparkles",
        "apple.intelligence": "sparkles",
        "brain.head.profile": "cpu",
        "externaldrive.badge.timemachine": "externaldrive.badge.checkmark",
        "externaldrive.fill.badge.plus": "externaldrive.badge.plus",
        "externaldrive.badge.plus": "externaldrive",
        "externaldrive.badge.exclamationmark": "externaldrive",
        "bolt.shield.fill": "bolt.fill",
        "stethoscope": "waveform.path.ecg.rectangle",
        "network.badge.shield.half.filled": "globe",
        "sparkles.tv.fill": "sparkles",
        "book.pages.fill": "book.fill",
        "signature": "pencil",
        "shield.lefthalf.filled.badge.checkmark": "checkmark.shield.fill",
        "person.2.badge.key.fill": "key.fill",
        "waveform.badge.mic": "waveform",
        "lock.open.trianglebadge.exclamationmark": "lock.open.fill",
        "lock.trianglebadge.exclamationmark": "lock.fill",
        "doc.zipper": "doc",
        "arrow.up.arrow.down.circle.fill": "arrow.clockwise",
        "xmark.octagon.fill": "xmark.circle.fill",
        "wand.and.stars": "sparkles",
        "chart.xyaxis.line": "chart.bar",
        "chart.bar.doc.horizontal": "chart.bar",
        "arrow.up.forward.app.fill": "square.and.arrow.up",
        "dot.scope": "scope",
        "loupe": "magnifyingglass",
        "gobackward": "arrow.counterclockwise",
        "tablecells": "list.bullet.rectangle",
        "wifi.exclamationmark": "wifi",
        "folder.badge.questionmark": "folder",
        "folder.badge.gearshape": "folder",
        "doc.badge.gearshape": "doc",
        "arrow.triangle.branch": "arrow.triangle.2.circlepath",
        "iphone.radiowaves.left.and.right": "iphone",
        "ant": "wifi",
        "character.cursor.ibeam": "character.cursor.ibeam",
        "curlybraces": "chevron.left.forwardslash.chevron.right",
        "square.stack.3d.up": "square.stack.3d.up",
        "shippingbox.circle.fill": "shippingbox",
        "gamecontroller.fill": "gamecontroller",
        "bolt.horizontal.circle.fill": "bolt.fill",
        "battery.100percent.bolt": "bolt.fill",
        "thermometer.medium": "thermometer",
        "line.3.horizontal.decrease": "line.3.horizontal.decrease",
        "slider.horizontal.3": "slider.horizontal.3",
        "hand.raised.fill": "hand.raised",
        "externaldrive.badge.checkmark": "externaldrive",
    ]
}

// MARK: - iOS 16 runtime tuning

enum iOS16RuntimeTuning {
    static func apply() {
        let major = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
        guard major < 17 else { return }

        // CSStore2 ("bdsl") fast container mapping does not exist on iOS 16.
        // Leaving `useCSStoreFastScan` at its default `true` makes
        // `loadSnapshot(allowInodeDiscovery: true)` run `csstore_scan_latest_paths`
        // over up to 15,000,000 inodes on every first lookup — a full-volume
        // inode walk that burns CPU/memory and can get the process jetsammed
        // right when a cache-cleaning page opens. The unsandboxed direct
        // enumeration in FSHandlers already covers container discovery.
        let key = CSStoreEngine.fastScanDefaultsKey
        if UserDefaults.standard.object(forKey: key) == nil {
            UserDefaults.standard.set(false, forKey: key)
            print("(TS) iOS16RuntimeTuning: 已关闭 iOS 16 上不存在的 CSStore2 inode 发现快扫描")
            print("(TS) iOS16RuntimeTuning: 已启用 iOS 16 安全开关渲染（绕开 UISwitch/CoreImage 空指针）")
        }

        // v3: install signal-safe reporter BEFORE reading the previous log.
        iOS16CrashReporter.install(logPath: crashLogPath())
        let log = crashLogPath()
        if fm.fileExists(atPath: log),
           let s = try? String(contentsOfFile: log, encoding: .utf8), !s.isEmpty {
            print(L("(TS) 检测到上次崩溃日志（\(log)）：\n\(String(s.prefix(12000)))"))
        }
        print(iOS16CrashReporter.startupSymbolicationReport())
    }

    static func crashLogPath() -> String {
        let dir = NSSearchPathForDirectoriesInDomains(.documentDirectory,
                                                      .userDomainMask, true).first
            ?? NSHomeDirectory()
        return (dir as NSString).appendingPathComponent("ErosionCrash.log")
    }

    // v2's signal() handlers called ObjC/Swift APIs (DateFormatter, UIDevice,
    // FileHandle) from a signal context — async-signal-unsafe and a possible
    // secondary SIGSEGV source. v3 delegates everything to iOS16CrashReporter,
    // whose handler only uses open/write/_exit on preallocated C buffers.

    static func recordException(_ ex: NSException) {
        CrashBreadcrumb.mark("objc-exception: \(ex.name.rawValue)")
        iOS16CrashReporter.writeNote("NSException \(ex.name.rawValue): \(ex.reason ?? "")")
    }
}
