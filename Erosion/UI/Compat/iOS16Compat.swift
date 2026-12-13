//
//  iOS16Compat.swift
//  Compile-compatibility layer for iOS 16 deployment target.
//  On iOS 26+ every branch resolves to the original SwiftUI API.
//

import SwiftUI

extension View {
    @ViewBuilder
    func glassCircleClear(interactive: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(interactive ? Glass.clear.interactive() : Glass.clear,
                             in: .circle)
        } else {
            self.background(.ultraThinMaterial, in: Circle())
        }
    }

    @ViewBuilder
    func glassCircleTinted(_ tint: Color?, interactive: Bool = false) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(interactive
                             ? Glass.clear.tint(tint).interactive()
                             : Glass.clear.tint(tint),
                             in: .circle)
        } else {
            self.background(.ultraThinMaterial, in: Circle())
        }
    }
}

// MARK: - iOS 16 backport: navigationDestination(item:) is iOS 17+
extension View {
    @ViewBuilder
    func navDestinationCompat<Item: Identifiable, D: View>(
        item: Binding<Item?>,
        @ViewBuilder destination: @escaping (Item) -> D
    ) -> some View {
        if #available(iOS 17.0, *) {
            self.navigationDestination(item: item, destination: destination)
        } else {
            self.navigationDestination(isPresented: Binding(
                get: { item.wrappedValue != nil },
                set: { newValue in if !newValue { item.wrappedValue = nil } }
            )) {
                if let value = item.wrappedValue {
                    destination(value)
                }
            }
        }
    }
}

struct LegacySearchEmptyState: View {
    let query: String
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "magnifyingglass").font(.system(size: 38))
                .foregroundStyle(.secondary)
            Text(LocalizationManager.isEnglish ? "No Results" : "无搜索结果")
                .font(.headline)
            Text("\(query)").font(.subheadline).foregroundStyle(.secondary)
        }
        .padding()
    }
}

struct LegacyFolderEmptyState: View {
    let title: String
    let message: String
    var body: some View {
        VStack(spacing: 10) {
            Label(title, systemImage: "folder").font(.headline)
            Text(message).font(.subheadline).foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
