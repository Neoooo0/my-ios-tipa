//
//  iOS16Appearance.swift
//  iOS 16.1.2 visual normalization. Only iOS 15+ APIs are used.
//

import SwiftUI
import UIKit

enum iOS16Appearance {
    static let cardRadius: CGFloat = 14
    static let statusGreen = Color(red: 0.20, green: 0.72, blue: 0.42)
    static let statusOrange = Color(red: 0.95, green: 0.62, blue: 0.16)
    static let statusGray = Color(red: 0.55, green: 0.57, blue: 0.62)
    static let accent = Color(red: 0.20, green: 0.48, blue: 0.95)

    /// iOS 16 renders translucent tab/nav bars by default with scrollEdgeAppearance
    /// unset; the iOS 26 SDK defaults differ. Normalize both so the three tabs and
    /// navigation titles stay readable on iOS 16.1.2.
    static func configure() {
        let tab = UITabBarAppearance()
        tab.configureWithOpaqueBackground()
        tab.backgroundColor = UIColor.systemBackground
        let tabItem = UITabBarItemAppearance()
        tabItem.normal.iconColor = UIColor.secondaryLabel
        tabItem.normal.titleTextAttributes = [.foregroundColor: UIColor.secondaryLabel]
        tabItem.selected.iconColor = UIColor.systemBlue
        tabItem.selected.titleTextAttributes = [.foregroundColor: UIColor.systemBlue]
        tab.stackedLayoutAppearance = tabItem
        tab.inlineLayoutAppearance = tabItem
        tab.compactInlineLayoutAppearance = tabItem
        UITabBar.appearance().standardAppearance = tab
        if #available(iOS 15.0, *) {
            UITabBar.appearance().scrollEdgeAppearance = tab
        }

        let nav = UINavigationBarAppearance()
        nav.configureWithOpaqueBackground()
        nav.backgroundColor = UIColor.systemBackground
        nav.titleTextAttributes = [.foregroundColor: UIColor.label]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor.label]
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        if #available(iOS 15.0, *) {
            UINavigationBar.appearance().scrollEdgeAppearance = nav
        }
    }
}
