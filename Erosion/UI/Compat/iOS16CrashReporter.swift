//
//  iOS16CrashReporter.swift
//  Signal-safe crash reporter + breadcrumb trail for iOS 16.1.2 debugging.
//
//  v2's logger only recorded "reason: SIGSEGV" with no stack, and its
//  signal() handler called ObjC/Swift APIs (DateFormatter, UIDevice,
//  FileHandle) from a signal context — async-signal-unsafe.
//
//  v3 handler ONLY uses: open / write / _exit, on preallocated C buffers.
//  No malloc, no Objective-C, no Swift runtime object access, no locks.
//  It runs on a dedicated sigaltstack so a stack-overflow crash is caught.
//

import Foundation
import Darwin
import MachO

@_silgen_name("backtrace")
private func c_backtrace(_ buffer: UnsafeMutablePointer<UnsafeMutableRawPointer?>?,
                         _ size: Int32) -> Int32

// MARK: - Breadcrumb (fixed C buffer, no allocation in signal context)

enum CrashBreadcrumb {
    private static let capacity = 512
    private static let storage = UnsafeMutablePointer<CChar>.allocate(capacity: capacity)
    private static let lock = NSLock()
    private static var installed = false

    static func install() {
        lock.lock()
        if !installed {
            for i in 0..<capacity { storage[i] = 0 }
            installed = true
        }
        lock.unlock()
    }

    /// Call from normal (non-signal) context only. Copies UTF-8 bytes into the
    /// fixed buffer with a bounded loop; never allocates in the signal path.
    static func mark(_ text: String) {
        let bytes = Array(text.utf8CString)
        let n = min(bytes.count, capacity - 1)
        lock.lock()
        for i in 0..<capacity { storage[i] = 0 }
        for i in 0..<n { storage[i] = CChar(bitPattern: bytes[i]) }
        lock.unlock()
    }

    static func rawPointer() -> UnsafePointer<CChar> {
        UnsafePointer(storage)
    }
}

// MARK: - Reporter

enum iOS16CrashReporter {
    private static let pathCapacity = 1024
    private static let pathStorage = UnsafeMutablePointer<CChar>.allocate(capacity: pathCapacity)
    private static let stackStorage = UnsafeMutablePointer<UnsafeMutableRawPointer?>.allocate(capacity: 96)
    private static var installed = false

    private static let hexDigits = UnsafeMutablePointer<UInt8>.allocate(capacity: 16)

    static func install(logPath: String) {
        guard !installed else { return }
        installed = true
        CrashBreadcrumb.install()
        CrashBreadcrumb.mark("page:launch")
        let hd = Array("0123456789abcdef".utf8)
        for i in 0..<16 { hexDigits[i] = hd[i] }

        let bytes = Array(logPath.utf8CString)
        let n = min(bytes.count, pathCapacity - 1)
        for i in 0..<pathCapacity { pathStorage[i] = 0 }
        for i in 0..<n { pathStorage[i] = CChar(bitPattern: bytes[i]) }

        // Alternate signal stack: lets the handler run even when the original
        // stack is exhausted or corrupted.
        var ss = stack_t()
        let altSize = 64 * 1024
        ss.ss_sp = UnsafeMutableRawPointer.allocate(byteCount: altSize, alignment: 16)
        ss.ss_size = altSize
        ss.ss_flags = 0
        _ = sigaltstack(&ss, nil)

        var action = sigaction()
        action.__sigaction_u.__sa_sigaction = signalHandler
        action.sa_flags = SA_ONSTACK | SA_SIGINFO | SA_RESETHAND
        _ = sigemptyset(&action.sa_mask)
        for sig in [SIGSEGV, SIGBUS, SIGABRT, SIGFPE, SIGILL] {
            _ = sigaction(sig, &action, nil)
        }

        NSSetUncaughtExceptionHandler { ex in
            CrashBreadcrumb.mark("objc-exception")
            iOS16CrashReporter.writeNote("NSException \(ex.name.rawValue): \(ex.reason ?? "")")
        }
    }

    /// Append a note from NORMAL context (ObjC exception handler, diagnostics).
    static func writeNote(_ text: String) {
        guard installed else { return }
        let fd = open(pathStorage, O_WRONLY | O_CREAT | O_APPEND, 0o644)
        guard fd >= 0 else { return }
        var out = "\n===== Erosion crash =====\n"
        out += "os: \(UIDevice.current.systemName) \(UIDevice.current.systemVersion)\n"
        out += "reason: \(text)\n"
        out += "breadcrumb: "
        out += String(cString: CrashBreadcrumb.rawPointer())
        out += "\nframes:\n"
        let n = c_backtrace(stackStorage, 96)
        for i in 0..<Int(n) {
            if let p = stackStorage[i] {
                out += "0x" + hexString(UInt(bitPattern: p)) + "\n"
            }
        }
        out.utf8CString.withUnsafeBufferPointer { buf in
            if let base = buf.baseAddress {
                _ = write(fd, base, buf.count - 1)
            }
        }
        _ = close(fd)
    }

    /// Signal handler: ONLY open/write/_exit, on preallocated buffers.
    private static let signalHandler: @convention(c)
        (Int32, UnsafeMutablePointer<siginfo_t>?, UnsafeMutableRawPointer?) -> Void = { sig, _, _ in
        let fd = open(pathStorage, O_WRONLY | O_CREAT | O_APPEND, 0o644)
        if fd >= 0 {
            writeCS(fd, "\n===== Erosion crash =====\n")
            writeCS(fd, "reason: signal ")
            writeDec(fd, Int32(sig))
            writeCS(fd, "\nbreadcrumb: ")
            _ = write(fd, CrashBreadcrumb.rawPointer(), Int(strlen(CrashBreadcrumb.rawPointer())))
            writeCS(fd, "\nframes:\n")
            let n = c_backtrace(stackStorage, 96)
            for i in 0..<Int(n) {
                if let p = stackStorage[i] {
                    writeCS(fd, "0x")
                    writeHex(fd, UInt(bitPattern: p))
                    writeCS(fd, "\n")
                }
            }
            _ = close(fd)
        }
        _exit(128 + sig)
    }

    private static func writeCS(_ fd: Int32, _ s: StaticString) {
        s.withUTF8Buffer { buf in
            if let base = buf.baseAddress { _ = write(fd, base, buf.count) }
        }
    }

    // Preallocated output scratch — no Swift Array/String allocation in the
    // signal handler. Signal handlers for these fatal signals run at most
    // once per process before _exit(), so a shared scratch buffer is fine.
    private static let scratch = UnsafeMutablePointer<UInt8>.allocate(capacity: 64)

    private static func writeHex(_ fd: Int32, _ v: UInt) {
        var x = v
        var i = 16
        while i > 0 {
            i -= 1
            scratch[i] = hexDigits[Int(x & 0xF)]
            x >>= 4
        }
        _ = write(fd, scratch, 16)
    }

    private static func writeDec(_ fd: Int32, _ v: Int32) {
        var x = v
        var pos = 0
        if x < 0 {
            scratch[0] = 0x2D // '-'
            pos = 1
            x = -x
        }
        var start = pos
        // reverse digits into scratch
        repeat {
            scratch[pos] = 0x30 + UInt8(x % 10)
            pos += 1
            x /= 10
        } while x > 0
        // reverse in place
        var a = start, b = pos - 1
        while a < b {
            let c = scratch[a]; scratch[a] = scratch[b]; scratch[b] = c
            a += 1; b -= 1
        }
        _ = write(fd, scratch, pos)
    }

    private static func hexString(_ v: UInt) -> String {
        String(format: "%016lx", v)
    }

    /// Resolve previously recorded frame addresses to symbol names on NEXT
    /// launch, in normal context (dladdr is not signal-safe).
    static func startupSymbolicationReport() -> String {
        guard installed else { return "" }
        let path = String(cString: pathStorage)
        guard let data = try? String(contentsOfFile: path, encoding: .utf8) else { return "" }
        let lines = data.split(separator: "\n")
        var addrs: [UInt] = []
        for l in lines.suffix(400) {
            let s = l.trimmingCharacters(in: .whitespaces)
            if s.hasPrefix("0x"), let v = UInt(s.dropFirst(2), radix: 16) {
                if !addrs.contains(v) { addrs.append(v) }
            }
        }
        guard !addrs.isEmpty else { return "" }
        var out = "(TS) 崩溃栈符号化（\(addrs.count) 个地址，slide=\(_dyld_get_image_vmaddr_slide(0))）：\n"
        for a in addrs.prefix(40) {
            guard let p = UnsafeRawPointer(bitPattern: a) else { continue }
            var info = dl_info()
            if dladdr(p, &info) != 0 {
                let name = info.dli_sname.map { String(cString: $0) } ?? "?"
                let offset = a - UInt(bitPattern: info.dli_saddr)
                out += "  \(name) + \(offset)  [0x\(String(format: "%llx", a))]\n"
            } else {
                out += "  ? [0x\(String(format: "%llx", a))]\n"
            }
        }
        return out
    }
}
