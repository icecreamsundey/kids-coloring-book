//
//  ShapeView.swift
//  ColoringBook
//
//  Renders one coloring region: white (or filled) with a bold black outline,
//  tappable to fill with the selected crayon color.
//

import SwiftUI

struct ShapeView: View {
    let shape: ShapeDef
    let hex: String
    var onTap: () -> Void = {}

    private var primPath: Path { ShapePaths.path(for: shape.prim) }

    private var rotation: Angle {
        if case let .ellipse(_, _, _, _, rot) = shape.prim, rot != 0 {
            return .degrees(Double(rot))
        }
        return .zero
    }

    var body: some View {
        primPath
            .fill(shape.fillable ? Color(hex: hex) : Color.clear)
            .overlay(
                primPath.stroke(
                    Color(hex: "#2D3436"),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
                )
            )
            .rotationEffect(rotation)
            .contentShape(primPath)
            .onTapGesture {
                if shape.fillable {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    withAnimation(.easeOut(duration: 0.12)) { onTap() }
                }
            }
            .allowsHitTesting(shape.fillable)
    }
}