//
//  ColoringBookApp.swift
//  ColoringBook — a free, child-friendly coloring book for iOS.
//
//  Requires: Xcode 15+, iOS 16.0+ deployment target, SwiftUI.
//

import SwiftUI

@main
struct ColoringBookApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.light)
        }
    }
}