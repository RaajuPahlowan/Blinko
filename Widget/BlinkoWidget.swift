//
//  BlinkoWidget.swift
//  Created by Raaju Pahlowan on 12/12/26.
//

import SwiftUI
import WidgetKit
import AppIntents

struct EyesEntry: TimelineEntry {
    let date: Date; let style: EyeStyle; let mood: Mood; let count: Int; let visible: Bool; let mode: String
    static func current() -> Self { Self(date: Date(), style: Shared.style, mood: Shared.mood, count: Shared.count, visible: Shared.visible, mode: Shared.defaults.string(forKey: "mode") ?? "Automatic Notch") }
}
struct EyesProvider: TimelineProvider {
    func placeholder(in context: Context) -> EyesEntry { .current() }
    func getSnapshot(in context: Context, completion: @escaping (EyesEntry) -> Void) { completion(.current()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<EyesEntry>) -> Void) { completion(Timeline(entries: [.current()], policy: .after(Date().addingTimeInterval(900)))) }
}
struct WidgetEyesView: View {
    let entry: EyesEntry
    @Environment(\.widgetFamily) private var family
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Eyes(style: entry.style, mood: entry.mood).frame(width: 66,height: 30).padding(5).background(.black,in: Capsule()).widgetAccentable()
                if family == .systemMedium { VStack(alignment: .leading) { Text(entry.style.rawValue.capitalized).font(.caption); Text(entry.mode).font(.caption2).foregroundStyle(.secondary) }; Spacer() }
            }
            Text(entry.mood.rawValue).font(.headline)
            if family == .systemSmall { Text(entry.style.rawValue.capitalized).font(.caption2) }
            Text("\(entry.count) boops today").font(.caption).foregroundStyle(.secondary)
            HStack {
                Button(intent: BoopIntent()) { Label("Boop",systemImage: "hand.tap") }.buttonStyle(.bordered)
                Button(intent: ToggleNotchIntent()) { Image(systemName: entry.visible ? "eye" : "eye.slash").accessibilityLabel("Toggle Fake Notch") }.buttonStyle(.bordered)
            }.font(.caption)
        }.frame(maxWidth: .infinity,maxHeight: .infinity,alignment: .leading)
            .containerBackground(for: .widget) { Color.gray.opacity(0.12) }
            .widgetURL(URL(string: "blinko://settings"))
    }
}
@main struct BlinkoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "BlinkoWidget", provider: EyesProvider()) { WidgetEyesView(entry: $0) }
            .configurationDisplayName("Blinko").description("Your little desktop companion.").supportedFamilies([.systemSmall,.systemMedium])
    }
}
