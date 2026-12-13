//
//  iOS16SafeToggle.swift
//  Root-cause fix for the iOS 16.1.2 SIGSEGV (8 identical .ips reports).
//
//  UIKit's UISwitch on/off image styling calls CoreUI's
//  +[CUIShapeEffectStack sharedCIContext] (dispatch_once), which builds a
//  CIContext via the EAGL/GLContext path. On iOS 16.1.2 with this TrollStore
//  fakesigned arm64 binary, CI::GLContext::GLContext ends up calling a NULL
//  function pointer: pc = 0, EXC_BAD_ACCESS at 0x0, on the main thread,
//  the first time a List cell containing a Toggle is created.
//
//  Fix: do not create a UISwitch on iOS < 17. Render the switch ourselves
//  with pure SwiftUI shapes. iOS 17+ keeps the original UIKit-backed Toggle.
//

import SwiftUI

/// Pure-SwiftUI switch track. No UIView, no UISwitch, no CoreUI styling.
struct iOS16SwitchTrack: View {
    @Binding var isOn: Bool
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            ZStack(alignment: isOn ? .trailing : .leading) {
                Capsule()
                    .fill(isOn ? Color.accentColor : Color(.systemGray4))
                    .opacity(isEnabled ? 1.0 : 0.45)
                    .frame(width: 51, height: 31)
                Circle()
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.18), radius: 1, x: 0, y: 1)
                    .frame(width: 27, height: 27)
                    .padding(.horizontal, 2)
            }
            .animation(.easeInOut(duration: 0.15), value: isOn)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(isOn ? "开启" : "关闭"))
        .accessibilityAddTraits(.isButton)
    }
}

/// Drop-in replacement for SwiftUI `Toggle` on iOS 16.
/// On iOS 17+ returns the original `Toggle` verbatim (no visual change).
struct SafeToggle<Label: View>: View {
    @Binding var isOn: Bool
    let label: Label

    init(isOn: Binding<Bool>, @ViewBuilder label: () -> Label) {
        self._isOn = isOn
        self.label = label()
    }

    var body: some View {
        if #available(iOS 17.0, *) {
            Toggle(isOn: $isOn) { label }
        } else {
            // Deliberately NO outer Button: some call sites put a Button inside
            // the label, and a nested Button would swallow that tap.
            HStack(spacing: 10) {
                label
                    .frame(maxWidth: .infinity, alignment: .leading)
                iOS16SwitchTrack(isOn: $isOn)
            }
        }
    }
}

extension SafeToggle where Label == Text {
    init(_ title: String, isOn: Binding<Bool>) {
        self.init(isOn: isOn) { Text(title) }
    }
}
