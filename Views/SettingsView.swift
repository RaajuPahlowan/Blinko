//
//  SettingsView.swift
//  Created by Raaju Pahlowan on 12/12/26.
//

import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @Bindable var prefs: Preferences
    let engine: EyePhysicsEngine
    @State private var login = SMAppService.mainApp.status == .enabled
    @State private var error = ""
    var body: some View {
        Form {
            Section("Preview") {
                Eyes(style: prefs.style, mood: engine.mood, blink: engine.blink, boop: engine.booping, phase: engine.phase).frame(width: 100,height: 42).padding(12).background(.black, in: Capsule()).onTapGesture { engine.boop() }
                Picker("Eye style", selection: $prefs.style) { ForEach(EyeStyle.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0) } }
                Text("Today's boops: \(engine.count)")
            }
            Section("Display") {
                Toggle("Show companion", isOn: $prefs.visible)
                Picker("Monitor", selection: $prefs.target) { ForEach(TargetDisplay.allCases, id: \.self) { Text($0.rawValue).tag($0) } }
                Picker("Mode", selection: $prefs.mode) { ForEach(DisplayMode.allCases, id: \.self) { Text($0.rawValue).tag($0) } }
                Toggle("Click through", isOn: $prefs.clickThrough)
                Toggle("Expand on hover", isOn: $prefs.hoverExpand)
                Slider(value: $prefs.width, in: 120...300) { Text("Width: \(Int(prefs.width))") }
                Slider(value: $prefs.height, in: 34...80) { Text("Height: \(Int(prefs.height))") }
            }
            Section("Behavior") {
                Slider(value: $prefs.sensitivity, in: 0.3...3) { Text("Sensitivity") }
                Slider(value: $prefs.spring, in: 0.10...0.5) { Text("Spring response") }
                Slider(value: $prefs.idle, in: 15...120) { Text("Sleep after \(Int(prefs.idle)) seconds") }
                Toggle("Boop sound", isOn: $prefs.sound)
                Toggle("Show Dock icon while customizing", isOn: $prefs.dock)
                Toggle("Launch at login", isOn: $login).onChange(of: login) { _, enabled in
                    do { if enabled { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }; error = "" } catch { self.error = error.localizedDescription }
                }
                if !error.isEmpty { Text(error).foregroundStyle(.red) }
            }
        }.formStyle(.grouped).frame(width: 480, height: 650)
    }
}
