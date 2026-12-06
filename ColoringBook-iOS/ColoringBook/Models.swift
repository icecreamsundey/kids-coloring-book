//
//  Models.swift
//  ColoringBook
//
//  Shape model + SVG geometry helpers. The shape data itself lives in
//  Pages.swift (generated from the web prototype by the included script).
//

import SwiftUI

struct ShapeDef {
    enum Prim {
        case circle(x: CGFloat, y: CGFloat, r: CGFloat)
        case ellipse(x: CGFloat, y: CGFloat, rx: CGFloat, ry: CGFloat, rotation: CGFloat)
        case rect(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, corner: CGFloat)
        case polygon([CGPoint])
        case svgPath(String)
    }

    let prim: Prim
    let fillable: Bool
}

extension Color {
    /// Initialize from a "#RRGGBB" hex string, same format as the web app.
    init(hex: String) {
        var s = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s.removeFirst() }
        var value: UInt64 = 0
        Scanner(string: s).scanHexInt64(&value)
        let r = Double((value & 0xFF0000) >> 16) / 255.0
        let g = Double((value & 0x00FF00) >> 8) / 255.0
        let b = Double(value & 0x0000FF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: 1.0)
    }
}

/// Converts the simple SVG geometry used by the pages into SwiftUI Paths,
/// including a minimal parser for the absolute-command path data (M L C Q T Z).
enum ShapePaths {

    static func path(for prim: ShapeDef.Prim) -> Path {
        switch prim {
        case .circle(let x, let y, let r):
            return Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))

        case .ellipse(let x, let y, let rx, let ry, _):
            return Path(ellipseIn: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2))

        case .rect(let x, let y, let w, let h, let corner):
            let rect = CGRect(x: x, y: y, width: w, height: h)
            if corner > 0 {
                return Path(roundedRect: rect,
                            cornerSize: CGSize(width: corner, height: corner),
                            style: .circular)
            }
            return Path(rect)

        case .polygon(let points):
            var path = Path()
            guard let first = points.first else { return path }
            path.move(to: first)
            for p in points.dropFirst() { path.addLine(to: p) }
            path.closeSubpath()
            return path

        case .svgPath(let d):
            return parseSVGPath(d)
        }
    }

    /// Minimal SVG path parser. The app's path data only uses absolute
    /// commands: M (move), L (line), C (cubic), Q (quadratic), T (smooth
    /// quadratic) and Z (close).
    static func parseSVGPath(_ d: String) -> Path {
        var path = Path()
        let chars = Array(d)
        var index = 0
        var current = CGPoint.zero
        var start = CGPoint.zero
        var lastQuadControl: CGPoint? = nil

        func nextNumber() -> CGFloat {
            while index < chars.count, ", \t\n\r".contains(chars[index]) { index += 1 }
            var text = ""
            while index < chars.count, "-0123456789.".contains(chars[index]) {
                text.append(chars[index])
                index += 1
            }
            return CGFloat(Double(text) ?? 0)
        }

        while index < chars.count {
            let c = chars[index]
            index += 1
            switch c {
            case "M":
                let p = CGPoint(x: nextNumber(), y: nextNumber())
                current = p; start = p
                path.move(to: p)
                lastQuadControl = nil
            case "L":
                let p = CGPoint(x: nextNumber(), y: nextNumber())
                current = p
                path.addLine(to: p)
                lastQuadControl = nil
            case "C":
                let c1 = CGPoint(x: nextNumber(), y: nextNumber())
                let c2 = CGPoint(x: nextNumber(), y: nextNumber())
                let to = CGPoint(x: nextNumber(), y: nextNumber())
                path.addCurve(to: to, control1: c1, control2: c2)
                current = to
                lastQuadControl = nil
            case "Q":
                let ctrl = CGPoint(x: nextNumber(), y: nextNumber())
                let to = CGPoint(x: nextNumber(), y: nextNumber())
                path.addQuadCurve(to: to, control: ctrl)
                current = to
                lastQuadControl = ctrl
            case "T":
                // Smooth quadratic: reflect the previous control point.
                let ctrl: CGPoint
                if let prev = lastQuadControl {
                    ctrl = CGPoint(x: 2 * current.x - prev.x, y: 2 * current.y - prev.y)
                } else {
                    ctrl = current
                }
                let to = CGPoint(x: nextNumber(), y: nextNumber())
                path.addQuadCurve(to: to, control: ctrl)
                current = to
                lastQuadControl = ctrl
            case "Z", "z":
                path.closeSubpath()
                current = start
                lastQuadControl = nil
            default:
                break // ignore unknown characters
            }
        }
        return path
    }
}