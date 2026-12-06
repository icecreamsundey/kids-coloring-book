//
//  ContentView.swift
//  ColoringBook
//
//  Main screen: drawing canvas, big crayon palette, big nav buttons,
//  page dots. Progress persists in UserDefaults.
//

import SwiftUI

enum Palette {
    static let colors = [
        "#E74C3C", "#E67E22", "#F9CA24", "#2ECC71", "#10AC84", "#54A0FF",
        "#5F27CD", "#E84393", "#FD79A8", "#A0522D", "#2D3436", "#FFFFFF"
    ]
    static let names = [
        "Red", "Orange", "Yellow", "Green", "Teal", "Blue",
        "Purple", "Magenta", "Pink", "Brown", "Black", "Eraser"
    ]
}

struct ContentView: View {
    @State private var pageIndex = 0
    @State private var selectedHex = Palette.colors[0]
    @State private var fills: [[String]]
    @State private var showClearAlert = false

    private static let storageKey = "fills_v1"

    init() {
        var decoded: [[String]] = []
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let stored = try? JSONDecoder().decode([[String]].self, from: data) {
            decoded = stored
        }
        // Make sure we always have one entry per page.
        while decoded.count < Pages.all.count { decoded.append([]) }
        _fills = State(initialValue: decoded)
    }

    private var page: ColoringPage { Pages.all[pageIndex] }

    /// Colors for the current page, padded with white for new pages.
    private var currentFills: [String] {
        let saved = fills[pageIndex]
        return (0..<page.shapes.count).map { i in
            i < saved.count ? saved[i] : "#FFFFFF"
        }
    }

    var body: some View {
        VStack(spacing: 10) {
            header
            canvas
            paletteGrid
            navRow
            dotsRow
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(colors: [Color("#FEF6E4"), Color("#E8F4FD")],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
        )
        .confirmationDialog("Clear this page and start over?",
                            isPresented: $showClearAlert, titleVisibility: .visible) {
            Button("Clear Page", role: .destructive) { clearPage() }
            Button("Keep Coloring", role: .cancel) {}
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(spacing: 2) {
            Text("🖍️ My Coloring Book")
                .font(.system(size: 28, weight: .heavy, design: .rounded))
                .foregroundColor(Color("#6C5CE7"))
            Text("\(page.name)  •  Page \(pageIndex + 1) of \(Pages.all.count)")
                .font(.system(size: 17, weight: .semibold, design: .rounded))
                .foregroundColor(Color("#E17055"))
        }
        .padding(.top, 4)
    }

    // MARK: - Canvas

    private var canvas: some View {
        ZStack {
            ForEach(page.shapes.indices, id: \.self) { i in
                ShapeView(shape: page.shapes[i], hex: currentFills[i]) {
                    fillShape(i)
                }
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
        .aspectRatio(1, contentMode: .fit)
        .frame(maxWidth: .infinity)
    }

    private func fillShape(_ index: Int) {
        var arr = currentFills
        arr[index] = selectedHex
        fills[pageIndex] = arr
        persist()
    }

    // MARK: - Palette

    private var paletteGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 6),
                  spacing: 10) {
            ForEach(Palette.colors.indices, id: \.self) { i in
                Button {
                    selectedHex = Palette.colors[i]
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                } label: {
                    ZStack {
                        Circle()
                            .fill(Color(hex: Palette.colors[i]))
                            .overlay(
                                Palette.colors[i] == "#FFFFFF"
                                    ? AnyView(Image(systemName: "arrow.uturn.backward")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(Color("#636E72")))
                                    : AnyView(EmptyView())
                            )
                            .overlay(
                                Circle().strokeBorder(selectedHex == Palette.colors[i]
                                                      ? Color.black : Color.white,
                                                      lineWidth: selectedHex == Palette.colors[i] ? 4 : 3)
                            )
                            .frame(width: 52, height: 52)
                            .scaleEffect(selectedHex == Palette.colors[i] ? 1.12 : 1.0)
                            .shadow(color: .black.opacity(0.2), radius: 3, y: 2)
                        )
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Palette.names[i])
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Buttons

    private var navRow: some View {
        HStack(spacing: 10) {
            bigButton("⬅️ Back", color: "#0984E3") { previousPage() }
            bigButton("🗑️ Clear", color: "#FDCB6E", textColor: Color("#6D4C00")) { showClearAlert = true }
            bigButton("📷 Save", color: "#E84393") { shareArtwork() }
            bigButton("Next ➡️", color: "#00B894") { nextPage() }
        }
    }

    private func bigButton(_ title: String, color: String,
                           textColor: Color = .white, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundColor(textColor)
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(Color(hex: color))
                .cornerRadius(18)
                .shadow(color: .black.opacity(0.25), radius: 0, y: 4)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
    }

    // MARK: - Page dots

    private var dotsRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Pages.all.indices, id: \.self) { i in
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) { pageIndex = i }
                    } label: {
                        Circle()
                            .fill(i == pageIndex ? Color("#6C5CE7") : Color("#DFE6E9"))
                            .frame(width: i == pageIndex ? 18 : 14,
                                   height: i == pageIndex ? 18 : 14)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Page \(i + 1): \(Pages.all[i].name)")
                }
            }
            .padding(.horizontal, 20)
        }
        .frame(height: 28)
    }

    // MARK: - Actions

    private func nextPage() {
        withAnimation(.easeInOut(duration: 0.25)) {
            pageIndex = (pageIndex + 1) % Pages.all.count
        }
    }

    private func previousPage() {
        withAnimation(.easeInOut(duration: 0.25)) {
            pageIndex = (pageIndex - 1 + Pages.all.count) % Pages.all.count
        }
    }

    private func clearPage() {
        fills[pageIndex] = []
        persist()
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(fills) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    /// Renders the current page to a PNG at 800×800 and opens the share
    /// sheet so kids/parents can save or print it.
    @MainActor
    private func shareArtwork() {
        let content = canvas.frame(width: 800, height: 800)
        let renderer = ImageRenderer(content: content)
        renderer.scale = 2
        guard let image = renderer.uiImage else { return }
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        let controller = UIActivityViewController(
            activityItems: [image],
            applicationActivities: nil
        )
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController {
            root.present(controller, animated: true)
        }
    }
}