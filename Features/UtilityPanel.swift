//
//  UtilityPanel.swift
//  Created by Raaju Pahlowan on 12/12/26.
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct UtilityPanel: View {
    @Bindable var model: IslandUtilities
    @State private var search = ""
    @State private var volume = 50.0
    @State private var adjustingVolume = false
    @Namespace private var selection

    var body: some View {
        VStack(spacing: 14) {
            navigation
            Group {
                if model.privacy {
                    VStack(spacing: 12) {
                        Image(systemName: "lock.shield").font(.system(size: 32, weight: .light))
                            .foregroundStyle(.white.opacity(0.65))
                        Text("A little privacy.").font(.system(size: 19, weight: .semibold))
                        Text("Your content is hidden. Clipboard capture is paused.")
                            .font(.caption).foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    content
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .padding(.horizontal, 20).padding(.bottom, 18).padding(.top, 2)
        .foregroundStyle(.white).tint(.white).preferredColorScheme(.dark)
        .buttonStyle(IslandButtonStyle())
        .onAppear { volume = model.spotifyVolume }
        .onChange(of: model.spotifyVolume) { _, value in if !adjustingVolume { volume = value } }
    }

    private var navigation: some View {
        HStack(spacing: 4) {
            ForEach(IslandUtilities.Tab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) { model.tab = tab }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: tab.symbol).font(.system(size: 12, weight: .semibold))
                        if model.tab == tab {
                            Text(tab == .music ? "Now Playing" : tab.rawValue)
                                .font(.system(size: 11, weight: .semibold)).lineLimit(1)
                        }
                    }
                    .foregroundStyle(model.tab == tab ? .white : .white.opacity(0.42))
                    .padding(.horizontal, model.tab == tab ? 11 : 9).frame(height: 30)
                    .background {
                        if model.tab == tab {
                            Capsule().fill(.white.opacity(0.12)).matchedGeometryEffect(id: "tab", in: selection)
                        }
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain).help(tab.rawValue).accessibilityLabel(tab.rawValue)
                .accessibilityAddTraits(model.tab == tab ? [.isSelected] : [])
            }
            Spacer(minLength: 0)
            Button { withAnimation(.easeInOut(duration: 0.2)) { model.privacy.toggle() } } label: {
                Image(systemName: model.privacy ? "lock.fill" : "lock.open")
                    .font(.system(size: 11, weight: .medium)).frame(width: 28, height: 28)
            }.help("Privacy mode").accessibilityLabel("Privacy mode")
        }
    }

    @ViewBuilder private var content: some View {
        switch model.tab {
        case .music: music
        case .focus: focus
        case .calendar:
            VStack(alignment: .leading, spacing: 12) {
                sectionHeading("Your day, at a glance", subtitle: "UP NEXT", symbol: "calendar")
                HStack { Text(model.calendarStatus).font(.caption).foregroundStyle(.secondary); Spacer(); Button("Load") { Task { await model.loadCalendar() } } }
                ScrollView {
                    VStack(spacing: 8) {
                        ForEach(model.events, id: \.eventIdentifier) { event in
                            HStack(spacing: 10) {
                                Capsule().fill(.orange).frame(width: 3, height: 30)
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(event.title ?? "Event").font(.system(size: 12, weight: .medium)).lineLimit(1)
                                    Text(event.startDate, style: .time).font(.caption2).foregroundStyle(.secondary)
                                }
                                Spacer()
                                if let url = event.url, ["https", "http"].contains(url.scheme ?? "") { Link(destination: url) { Image(systemName: "arrow.up.right") }.help("Open event") }
                            }.padding(10).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
            }
        case .battery:
            VStack(alignment: .leading, spacing: 14) {
                sectionHeading("A little more energy", subtitle: "POWER", symbol: "bolt.fill")
                if let battery = model.battery {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(battery)").font(.system(size: 58, weight: .light, design: .rounded))
                        Text("%").font(.system(size: 24, weight: .light)).foregroundStyle(.secondary)
                        Spacer()
                        Image(systemName: model.charging ? "battery.100percent.bolt" : "battery.100percent")
                            .font(.system(size: 32, weight: .light)).foregroundStyle(.mint)
                    }
                    ProgressView(value: Double(battery), total: 100).tint(.mint)
                    Label(model.charging ? "Connected to power" : "Enjoy the freedom. You're on battery.", systemImage: model.charging ? "bolt.fill" : "leaf")
                        .font(.caption).foregroundStyle(.secondary)
                } else {
                    Text("No battery on this Mac.").font(.subheadline).foregroundStyle(.secondary).padding(.top, 20)
                }
            }.padding(16).background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 20))
        case .clips:
            VStack(spacing: 10) {
                Toggle("Capture clipboard", isOn: $model.captureClipboard).font(.caption).toggleStyle(.switch).controlSize(.mini)
                HStack {
                    Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                    TextField("Find a copied thought…", text: $search).textFieldStyle(.plain)
                    Button("Clear") { model.clips.removeAll() }.disabled(model.clips.isEmpty)
                }.font(.caption).padding(10).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 10))
                if model.clips.isEmpty { emptyState("A home for your copies", detail: "Enable capture to keep text here during this session.", symbol: "doc.on.clipboard") }
                else {
                    ScrollView { VStack(spacing: 6) {
                        ForEach(model.clips.filter { search.isEmpty || $0.localizedCaseInsensitiveContains(search) }, id: \.self) { clip in
                            HStack { Text(clip).font(.caption).lineLimit(1); Spacer(); Button("Copy") { model.copy(clip) } }
                                .padding(10).background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 10))
                        }
                    } }
                }
            }
        case .files:
            VStack(spacing: 10) {
                HStack { Text("Your little pocket").font(.system(size: 16, weight: .semibold)); Spacer(); Button("Clear") { model.files.removeAll() }.disabled(model.files.isEmpty) }
                if model.files.isEmpty {
                    emptyState("Drop it. Keep it close.", detail: "Drop files onto the island. Drag them out whenever you need.", symbol: "tray.and.arrow.down")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(RoundedRectangle(cornerRadius: 18).strokeBorder(.white.opacity(0.14), style: StrokeStyle(lineWidth: 1, dash: [5, 5])))
                } else {
                    ScrollView { VStack(spacing: 6) {
                        ForEach(model.files, id: \.self) { url in
                            HStack(spacing: 10) {
                                Image(systemName: "doc.fill").foregroundStyle(.blue.opacity(0.8))
                                Text(url.lastPathComponent).font(.caption).lineLimit(1); Spacer()
                                Button { model.files.removeAll { $0 == url } } label: { Image(systemName: "xmark").font(.caption2) }.help("Remove file")
                            }.padding(10).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 10))
                                .onDrag { NSItemProvider(contentsOf: url) ?? NSItemProvider() }
                        }
                    } }
                }
            }.dropDestination(for: URL.self) { urls, _ in model.addFiles(urls); return !urls.isEmpty }
        case .notes:
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("A thought worth keeping").font(.system(size: 16, weight: .semibold))
                    Spacer()
                    Label("Saved", systemImage: "checkmark.circle.fill").font(.system(size: 10)).foregroundStyle(.secondary)
                }
                TextEditor(text: $model.notes).font(.system(size: 13)).lineSpacing(4)
                    .scrollContentBackground(.hidden).padding(10)
                    .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 16))
            }
        }
    }

    private var music: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                artwork
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 5) {
                        Circle().fill(model.spotifyPlaying ? .green : .white.opacity(0.35)).frame(width: 4, height: 4)
                        Text(model.spotifyPlaying ? "PLAYING FROM SPOTIFY" : "SPOTIFY")
                            .font(.system(size: 8, weight: .semibold)).tracking(1.6).foregroundStyle(.white.opacity(0.4))
                    }
                    Text(model.trackTitle.isEmpty ? "Your next favorite." : model.trackTitle)
                        .font(.system(size: 20, weight: .semibold)).tracking(-0.5).lineLimit(1)
                    Text(model.trackArtist.isEmpty ? "Press play in Spotify to settle in." : model.trackArtist)
                        .font(.system(size: 12)).foregroundStyle(.white.opacity(0.48)).lineLimit(1)
                }.frame(maxWidth: .infinity, alignment: .leading)
                equalizer
            }
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let elapsed = model.playbackPosition(at: context.date)
                VStack(spacing: 5) {
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule().fill(.white.opacity(0.1))
                            Capsule().fill(.white.opacity(0.75))
                                .frame(width: geometry.size.width * (model.trackDuration > 0 ? elapsed / model.trackDuration : 0))
                        }
                    }.frame(height: 3)
                    HStack {
                        Text(time(elapsed)); Spacer(); Text("−" + time(max(0, model.trackDuration - elapsed)))
                    }.font(.system(size: 9, weight: .medium, design: .monospaced)).foregroundStyle(.white.opacity(0.35))
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Playback progress")
                .accessibilityValue("\(time(elapsed)) of \(time(model.trackDuration))")
            }
            HStack {
                HStack(spacing: 7) {
                    Image(systemName: "speaker.fill").font(.system(size: 9)).foregroundStyle(.secondary)
                    Slider(value: $volume, in: 0...100, onEditingChanged: { editing in
                        adjustingVolume = editing
                        if !editing { model.setSpotifyVolume(volume) }
                    }).controlSize(.mini).frame(width: 64).accessibilityLabel("Spotify volume")
                }.frame(width: 100, alignment: .leading).disabled(model.trackTitle.isEmpty)
                Spacer(minLength: 8)
                HStack(spacing: 16) {
                    Button { model.media(18) } label: { Image(systemName: "backward.end.fill").font(.system(size: 16)).frame(width: 24, height: 32) }.accessibilityLabel("Previous track")
                    Button { model.media(16) } label: {
                        Image(systemName: model.spotifyPlaying ? "pause.fill" : "play.fill")
                            .font(.system(size: 17, weight: .semibold)).foregroundStyle(.black)
                            .offset(x: model.spotifyPlaying ? 0 : 1).frame(width: 42, height: 42)
                            .background(.white, in: Circle())
                    }.buttonStyle(.plain).accessibilityLabel(model.spotifyPlaying ? "Pause" : "Play")
                    Button { model.media(17) } label: { Image(systemName: "forward.end.fill").font(.system(size: 16)).frame(width: 24, height: 32) }.accessibilityLabel("Next track")
                }
                Spacer(minLength: 8)
                Button { if let url = URL(string: "spotify:") { NSWorkspace.shared.open(url) } } label: {
                    Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .medium))
                        .frame(width: 30, height: 30).background(.white.opacity(0.06), in: Circle())
                }.frame(width: 100, alignment: .trailing).help("Open Spotify").accessibilityLabel("Open Spotify")
            }
        }
        .padding(16)
        .background {
            RoundedRectangle(cornerRadius: 22).fill(
                LinearGradient(colors: [Color(red: 0.07, green: 0.065, blue: 0.09), Color(white: 0.025)], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
        }
        .overlay { RoundedRectangle(cornerRadius: 22).strokeBorder(.white.opacity(0.055), lineWidth: 0.5) }
        .overlay(alignment: .bottom) {
            if model.trackTitle.isEmpty {
                HStack(spacing: 8) {
                    Text(model.musicStatus).font(.system(size: 10)).foregroundStyle(.secondary).lineLimit(2)
                    Button("Retry") { model.refreshSpotify(retry: true) }.font(.system(size: 10, weight: .medium))
                }.padding(.horizontal, 8).offset(y: 30)
            }
        }
    }

    private var artwork: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15).fill(LinearGradient(colors: [Color(red: 0.32, green: 0.28, blue: 0.55), Color(red: 0.12, green: 0.15, blue: 0.23)], startPoint: .topLeading, endPoint: .bottomTrailing))
            if let url = model.trackArtworkURL {
                AsyncImage(url: url) { image in image.resizable().scaledToFill() } placeholder: { Image(systemName: "music.note").font(.system(size: 26, weight: .light)).foregroundStyle(.white.opacity(0.6)) }
            } else {
                Image(systemName: "music.note").font(.system(size: 26, weight: .light)).foregroundStyle(.white.opacity(0.6))
            }
        }
        .frame(width: 76, height: 76).clipShape(RoundedRectangle(cornerRadius: 15))
        .overlay { RoundedRectangle(cornerRadius: 15).strokeBorder(.white.opacity(0.12), lineWidth: 0.5) }
        .shadow(color: .black.opacity(0.4), radius: 10, y: 5).accessibilityHidden(true)
    }

    private var equalizer: some View {
        IslandEqualizer(playing: model.spotifyPlaying)
    }

    private var focus: some View {
        HStack(spacing: 24) {
            ZStack {
                Circle().stroke(.white.opacity(0.06), lineWidth: 5)
                Circle().trim(from: 0, to: max(0, min(1, Double(model.seconds) / Double(max(1, model.focusMinutes * 60)))))
                    .stroke(AngularGradient(colors: [.indigo.opacity(0.6), .cyan, .white], center: .center), style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 5) {
                    Text(String(format: "%02d:%02d", model.seconds / 60, model.seconds % 60))
                        .font(.system(size: 34, weight: .light, design: .rounded)).monospacedDigit().tracking(-1)
                    Text(model.running ? "IN THE ZONE" : "TAKE YOUR TIME")
                        .font(.system(size: 7, weight: .semibold)).tracking(1.6).foregroundStyle(.secondary)
                }
            }.frame(width: 150, height: 150).padding(4)
            VStack(alignment: .leading, spacing: 13) {
                Text("Make room\nfor focus.").font(.system(size: 23, weight: .semibold)).tracking(-0.6)
                Stepper("\(model.focusMinutes) minutes", value: $model.focusMinutes, in: 1...120)
                    .font(.caption).foregroundStyle(.secondary).disabled(model.running)
                    .onChange(of: model.focusMinutes) { _, _ in model.resetFocus() }
                HStack(spacing: 8) {
                    Button { model.toggleFocus() } label: {
                        Label(model.running ? "Pause" : "Begin", systemImage: model.running ? "pause.fill" : "play.fill")
                            .font(.system(size: 11, weight: .semibold)).foregroundStyle(.black)
                            .padding(.horizontal, 16).padding(.vertical, 10).background(.white, in: Capsule())
                    }.buttonStyle(.plain)
                    Button { model.resetFocus() } label: { Image(systemName: "arrow.counterclockwise").frame(width: 30, height: 30) }.help("Reset focus")
                }
            }.frame(maxWidth: .infinity, alignment: .leading)
        }.padding(14).frame(maxWidth: .infinity)
            .background(.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 22))
    }

    private func sectionHeading(_ title: String, subtitle: String, symbol: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(subtitle).font(.system(size: 8, weight: .semibold)).tracking(2).foregroundStyle(.secondary)
                Text(title).font(.system(size: 17, weight: .semibold)).tracking(-0.4)
            }
            Spacer()
            Image(systemName: symbol).font(.system(size: 20, weight: .light)).foregroundStyle(.white.opacity(0.35))
        }
    }
    private func emptyState(_ title: String, detail: String, symbol: String) -> some View {
        VStack(spacing: 9) {
            Image(systemName: symbol).font(.system(size: 26, weight: .ultraLight)).foregroundStyle(.white.opacity(0.45))
            Text(title).font(.system(size: 14, weight: .medium))
            Text(detail).font(.system(size: 11)).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity, maxHeight: .infinity).padding(16)
    }
    private func time(_ value: Double) -> String {
        let seconds = Int(max(0, value))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

private extension IslandUtilities.Tab {
    var symbol: String {
        switch self {
        case .music: "play.fill"
        case .focus: "timer"
        case .calendar: "calendar"
        case .battery: "bolt.fill"
        case .clips: "doc.on.clipboard"
        case .files: "tray"
        case .notes: "square.and.pencil"
        }
    }
}

private struct IslandButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.5 : 1)
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

private struct IslandEqualizer: View {
    let playing: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var body: some View {
        TimelineView(.animation(minimumInterval: 0.12, paused: !playing || reduceMotion)) { context in
            HStack(alignment: .center, spacing: 2.5) {
                ForEach(0..<4) { index in
                    Capsule().fill(LinearGradient(colors: [.orange.opacity(0.6), .pink.opacity(0.8)], startPoint: .top, endPoint: .bottom))
                        .frame(width: 2, height: playing ? 5 + 13 * abs(sin(context.date.timeIntervalSinceReferenceDate * 3 + Double(index) * 1.7)) : 4)
                }
            }.frame(width: 18, height: 24)
        }.accessibilityLabel(playing ? "Playing" : "Paused")
    }
}
