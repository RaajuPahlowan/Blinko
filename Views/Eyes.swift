//
//  Eyes.swift
//  Created by Raaju Pahlowan on 12/12/26.
//

import SwiftUI

struct Eyes: View {
    var style: EyeStyle
    var mood: Mood = .watching
    var direction: CGPoint = .zero
    var blink = false
    var boop = false
    var phase = 0.0
    var response = 0.18
    var body: some View {
        HStack(spacing: 8) { eye(-1); eye(1) }
            .scaleEffect(boop ? 0.88 : 1)
            .animation(.spring(response: 0.35, dampingFraction: 0.55), value: boop)
            .accessibilityLabel("\(mood.rawValue) eyes")
    }
    private func eye(_ side: Double) -> some View {
        GeometryReader { g in
            let d = min(g.size.width, g.size.height)
            let x = mood == .dizzy ? cos(phase + side * 0.3) * 0.8 : direction.x
            let y = mood == .dizzy ? sin(phase + side * 0.3) * 0.8 : direction.y
            let closed = blink || boop
            let sleepy = mood == .sleepy || style == .chill
            ZStack {
                Ellipse().fill(style == .mono ? Color.black : Color.white)
                if style == .mono { Ellipse().strokeBorder(.white, lineWidth: 1.5) }
                Circle().fill(style == .mono ? Color.white : Color.black)
                    .frame(width: d * 0.43, height: d * 0.43)
                    .overlay(alignment: .topLeading) { if style == .classic { Circle().fill(.white.opacity(0.9)).frame(width: d * 0.1).padding(d * 0.07) } }
                    .offset(x: x * d * 0.23, y: y * d * 0.23)
                    .animation(.spring(response: response, dampingFraction: 0.65), value: x)
                    .animation(.spring(response: response, dampingFraction: 0.65), value: y)
                if sleepy { VStack(spacing: 0) { Color.black.frame(height: d * 0.43); Spacer(minLength: 0) } }
            }
            .frame(width: d, height: d).clipShape(Ellipse())
            .scaleEffect(y: closed ? 0.09 : 1)
            .animation(.easeInOut(duration: 0.10), value: closed)
            .overlay(alignment: .top) { if style == .cartoon { Capsule().fill(.white).frame(width: d * 0.7, height: 2.5).rotationEffect(.degrees(mood == .focused ? side * 18 : -side * 6)).offset(y: -4) } }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }.aspectRatio(1, contentMode: .fit)
    }
}
