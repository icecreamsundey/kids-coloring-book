# ColoringBook — iOS App

A free, child-friendly coloring book for iPhone. 20 coloring pages, tap-to-fill,
big buttons, progress is saved automatically, and finished art can be shared or
printed as a PNG.

The same pages are mirrored in the web prototype (`../ColoringBook.html`),
which you can use on any iPhone today via *Share → Add to Home Screen*.

## Files

| File | Purpose |
|---|---|
| `ColoringBook/ColoringBookApp.swift` | App entry point |
| `ColoringBook/ContentView.swift` | Main screen: canvas, palette, big buttons, page dots |
| `ColoringBook/ShapeView.swift` | One tappable coloring region (fill + bold outline) |
| `ColoringBook/Models.swift` | Shape model, hex colors, SVG path → SwiftUI Path parser |
| `ColoringBook/Pages.swift` | **Generated** — all 20 pages of shape data (don't edit by hand) |

## Building on a Mac

Requirements: a Mac with **Xcode 15 or newer** (free from the App Store).
Deployment target: **iOS 16.0+** (uses `ImageRenderer` for PNG export).

1. In Xcode: **File → New → Project → iOS → App**
   - Product name: `ColoringBook`
   - Interface: **SwiftUI**, Language: **Swift**
   - Minimum deployment: set to **iOS 16.0**
2. Delete the template's `ContentView.swift`, then drag the five files from
   the `ColoringBook/` folder in this repo into the Xcode project
   (check "Copy items if needed" + add to the ColoringBook target).
3. Press **▶ Run** with a simulator or a connected iPhone.
   - For a physical iPhone: Xcode → Settings → Accounts → add a free
     **Apple ID**, then set your team under target → *Signing & Capabilities*.
     Free accounts install the app on your own devices immediately — no fees.

## Distribution (the honest part)

- **Free (today, $0):** share the web prototype via AirDrop/email or host it
  on GitHub Pages; kids add it to their Home Screen and it behaves like an app.
- **Free tier, native:** with a free Apple ID you can run the native app on
  your own devices only (max 3 apps, 7-day provisioning re-signing).
- **App Store:** publishing requires Apple's **$99/year Developer Program**,
  even for a free app. Once you have it, *Product → Archive → Distribute*.

## Adding pages

Pages are plain data. Edit `Pages.swift` (or, better, add the page to
`ColoringBook.html` and regenerate) using the same shape vocabulary:
circles, ellipses, rects, polygons, and simple M/L/C/Q/T/Z paths in a
400×400 coordinate space.