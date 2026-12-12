//
//  Preferences.swift
//  Created by Raaju Pahlowan on 12/12/26.
//

import SwiftUI
import Observation

@MainActor @Observable final class Preferences {
    var visible = Shared.visible { didSet { save(visible, "visible") } }
    var style = Shared.style { didSet { save(style.rawValue, "style") } }
    var target = TargetDisplay(rawValue: Shared.defaults.string(forKey: "target") ?? "") ?? .all { didSet { save(target.rawValue, "target") } }
    var mode = DisplayMode(rawValue: Shared.defaults.string(forKey: "mode") ?? "") ?? .automatic { didSet { save(mode.rawValue, "mode") } }
    var clickThrough = Shared.defaults.bool(forKey: "clickThrough") { didSet { save(clickThrough, "clickThrough") } }
    var width = Shared.defaults.object(forKey: "width") as? Double ?? 190 { didSet { save(width, "width") } }
    var height = Shared.defaults.object(forKey: "height") as? Double ?? 44 { didSet { save(height, "height") } }
    var sensitivity = Shared.defaults.object(forKey: "sensitivity") as? Double ?? 1 { didSet { save(sensitivity, "sensitivity") } }
    var spring = Shared.defaults.object(forKey: "spring") as? Double ?? 0.18 { didSet { save(spring, "spring") } }
    var idle = Shared.defaults.object(forKey: "idle") as? Double ?? 45 { didSet { save(idle, "idle") } }
    var sound = Shared.defaults.bool(forKey: "sound") { didSet { save(sound, "sound") } }
    var hoverExpand = Shared.defaults.bool(forKey: "hoverExpand") { didSet { save(hoverExpand, "hoverExpand") } }
    var dock = Shared.defaults.bool(forKey: "dock") { didSet { save(dock, "dock") } }
    @ObservationIgnored private var syncing = false
    @ObservationIgnored var onChange: (() -> Void)?
    private func save(_ value: Any, _ key: String) { guard !syncing else { return }; Shared.defaults.set(value, forKey: key); onChange?(); if ["visible", "style", "mode"].contains(key) { Shared.notify() } }
    func sync() { guard visible != Shared.visible || style != Shared.style else { return }; syncing = true; visible = Shared.visible; style = Shared.style; syncing = false; onChange?() }
}
