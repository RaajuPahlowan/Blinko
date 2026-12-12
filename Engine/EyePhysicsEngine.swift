//
//  EyePhysicsEngine.swift
//  Created by Raaju Pahlowan on 12/12/26.
//

import AppKit
import SwiftUI
import Observation
import CoreGraphics

@MainActor @Observable final class EyePhysicsEngine {
    private(set) var cursor = NSEvent.mouseLocation
    private(set) var mood: Mood = .watching
    private(set) var blink = false
    private(set) var booping = false
    private(set) var phase = 0.0
    private(set) var count = Shared.count
    private var last = NSEvent.mouseLocation
    private var lastAngle: Double?
    private var spin = 0.0
    private var dizzyUntil = Date.distantPast
    private var nextBlink = Date().addingTimeInterval(4)
    private var blinkUntil = Date.distantPast
    private var boopUntil = Date.distantPast
    private var lastMotion = Date()
    private var lastWidgetReload = Date.distantPast
    private var lastBoop = Shared.defaults.string(forKey: "boopID")
    private var timer: Timer?
    private let prefs: Preferences
    init(_ prefs: Preferences) { self.prefs = prefs }
    func start() {
        guard timer == nil else { return }
        let t = Timer(timeInterval: 1.0 / 30, repeats: true) { [weak self] _ in Task { @MainActor in self?.tick() } }
        RunLoop.main.add(t, forMode: .common); timer = t
    }
    func stop() { timer?.invalidate(); timer = nil }
    func boop() { Shared.boop(); syncBoop() }
    func syncBoop() { if count != Shared.count { count = Shared.count }; let id = Shared.defaults.string(forKey: "boopID"); guard id != lastBoop else { return }; lastBoop = id; boopUntil = Date().addingTimeInterval(0.55); if prefs.sound { NSSound.beep() } }
    private func tick() {
        let now = Date(); let p = NSEvent.mouseLocation; let dx = p.x-last.x; let dy = p.y-last.y; let speed = hypot(dx,dy)
        if cursor != p { cursor = p }; last = p; if mood == .dizzy { phase += 0.15 }
        if speed > 1 { lastMotion = now }
        if speed > 12 { let angle = atan2(dy,dx); if let a = lastAngle { let delta = atan2(sin(angle-a),cos(angle-a)); spin = spin * 0.94 + delta; if abs(spin) > 4.8 { dizzyUntil = now.addingTimeInterval(2.4); spin = 0 } }; lastAngle = angle } else { spin *= 0.85; lastAngle = nil }
        // Pointer-only idle detection avoids keyboard monitoring.
        let idle = now.timeIntervalSince(lastMotion)
        let newMood: Mood = now < dizzyUntil ? .dizzy : idle > prefs.idle ? .sleepy : speed > 18 ? .focused : .watching
        if mood != newMood { mood = newMood; Shared.defaults.set(mood.rawValue, forKey: "mood"); if now.timeIntervalSince(lastWidgetReload) > 30 || mood == .sleepy || mood == .dizzy { lastWidgetReload = now; Shared.notify() } }
        if now >= nextBlink { blinkUntil = now.addingTimeInterval(0.14); nextBlink = now.addingTimeInterval(Double.random(in: 3...7)) }
        if blink != (now < blinkUntil) { blink = now < blinkUntil }; if booping != (now < boopUntil) { booping = now < boopUntil }; syncBoop()
    }
}
