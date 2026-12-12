// Render README previews from the app's actual SwiftUI views.
// Run through Scripts/render-docs.sh on macOS.
import AppKit
import SwiftUI

private struct DocumentationIsland: View {
    let model: IslandUtilities
    var body: some View {
        VStack(spacing: 0) {
            Eyes(style: .classic).frame(width: 58, height: 28).frame(height: 44)
            UtilityPanel(model: model).frame(maxHeight: .infinity)
        }
        .frame(width: 480, height: 324)
        .background(.black, in: RoundedRectangle(cornerRadius: 30))
        .overlay { RoundedRectangle(cornerRadius: 30).strokeBorder(.white.opacity(0.12), lineWidth: 0.75) }
    }
}

private struct DocumentationHero: View {
    let music: IslandUtilities
    let focus: IslandUtilities
    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("blinko.").font(.system(size: 64, weight: .semibold)).tracking(-3)
                    Text("Your Mac, with personality.").font(.system(size: 23, weight: .regular)).foregroundStyle(.white.opacity(0.65))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 7) {
                    Text("A little companion. A lot within reach.").font(.system(size: 16, weight: .medium))
                    Text("NATIVE macOS  ·  SWIFTUI  ·  SPOTIFY").font(.system(size: 10, weight: .semibold)).tracking(2).foregroundStyle(.white.opacity(0.4))
                }
            }
            HStack(alignment: .top, spacing: 28) {
                VStack(alignment: .leading, spacing: 14) {
                    DocumentationIsland(model: music)
                    Label("Your music, one click away", systemImage: "music.note").font(.system(size: 13, weight: .medium)).foregroundStyle(.white.opacity(0.55)).padding(.leading, 8)
                }
                VStack(alignment: .leading, spacing: 14) {
                    DocumentationIsland(model: focus)
                    Label("A little space to focus", systemImage: "timer").font(.system(size: 13, weight: .medium)).foregroundStyle(.white.opacity(0.55)).padding(.leading, 8)
                }
            }
            HStack(spacing: 12) {
                Eyes(style: .classic).frame(width: 48, height: 23).frame(width: 150, height: 36).background(.black, in: Capsule())
                Text("Quiet when closed. Useful when opened.").font(.system(size: 13)).foregroundStyle(.white.opacity(0.5))
                Spacer()
                Text("UI previews · sample content").font(.system(size: 10)).foregroundStyle(.white.opacity(0.3))
            }
        }
        .padding(46).frame(width: 1080, height: 680)
        .foregroundStyle(.white)
        .background(LinearGradient(colors: [Color(red: 0.105, green: 0.11, blue: 0.16), Color(red: 0.045, green: 0.05, blue: 0.075)], startPoint: .topLeading, endPoint: .bottomTrailing))
    }
}

private struct DocumentationEyes: View {
    var body: some View {
        HStack(spacing: 16) {
            ForEach(EyeStyle.allCases, id: \.self) { style in
                VStack(spacing: 18) {
                    Eyes(style: style).frame(width: 76, height: 34)
                        .frame(width: 160, height: 64).background(.black, in: Capsule())
                    Text(style.rawValue.capitalized).font(.system(size: 13, weight: .medium)).foregroundStyle(.white.opacity(0.65))
                }.frame(maxWidth: .infinity)
            }
        }.padding(28).frame(width: 960, height: 160)
            .background(Color(red: 0.055, green: 0.06, blue: 0.085))
    }
}

@main struct RenderDocumentation {
    @MainActor static func main() throws {
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.prohibited)
        guard CommandLine.arguments.count == 2 else { fatalError("Pass the output image directory") }
        let directory = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        // These fixtures never start timers, read Spotify, access calendars, or write preferences.
        let music = IslandUtilities()
        music.tab = .music
        music.trackTitle = "Golden Hour"
        music.trackArtist = "Lumen Coast · Low Tide"
        music.spotifyPlaying = true
        music.trackDuration = 261
        music.trackPosition = 80
        music.trackUpdatedAt = Date.distantFuture // Keep the documentation timestamp stable.
        music.spotifyVolume = 62
        let focus = IslandUtilities()
        focus.tab = .focus
        try render(DocumentationIsland(model: music), size: CGSize(width: 480, height: 324), to: directory.appendingPathComponent("music.png"))
        try render(DocumentationIsland(model: focus), size: CGSize(width: 480, height: 324), to: directory.appendingPathComponent("focus.png"))
        try render(DocumentationHero(music: music, focus: focus), size: CGSize(width: 1080, height: 680), to: directory.appendingPathComponent("hero.png"))
        try render(DocumentationEyes(), size: CGSize(width: 960, height: 160), to: directory.appendingPathComponent("eye-styles.png"))
        print("Rendered hero, music, focus, and eye-style previews.")
    }

    @MainActor private static func render<Content: View>(_ content: Content, size: CGSize, to url: URL) throws {
        let view = NSHostingView(rootView: content)
        view.frame = CGRect(origin: .zero, size: size)
        let window = NSWindow(contentRect: view.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.contentView = view
        view.layoutSubtreeIfNeeded()
        RunLoop.main.run(until: Date().addingTimeInterval(0.3))
        guard let bitmap = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { fatalError("Cannot create preview bitmap") }
        view.cacheDisplay(in: view.bounds, to: bitmap)
        guard let png = bitmap.representation(using: .png, properties: [:]) else { fatalError("Cannot encode preview") }
        try png.write(to: url)
    }
}
