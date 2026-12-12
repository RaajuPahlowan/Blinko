//
//  OverlayManager.swift
//  Created by Raaju Pahlowan on 12/12/26.
//

import AppKit
import SwiftUI
import CoreGraphics

@MainActor final class IslandPanel: NSPanel {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }
}
struct OverlayEyes: View {
    let prefs: Preferences; let engine: EyePhysicsEngine; let panel: NSPanel; let utilities: IslandUtilities
    @State private var expanded = false
    var body: some View {
        let center = CGPoint(x: panel.frame.midX, y: panel.frame.maxY - prefs.height / 2)
        let dx = engine.cursor.x-center.x; let dy = center.y-engine.cursor.y
        let divisor = max(100 / prefs.sensitivity, hypot(dx,dy))
        VStack(spacing: 0) {
            Button {
                engine.boop()
                if !expanded && !utilities.privacy && utilities.spotifyPlaying { utilities.tab = .music }
                resize(!expanded)
            } label: {
                HStack(spacing: 8) {
                    Eyes(style: prefs.style, mood: utilities.running && engine.mood == .watching ? .focused : engine.mood, direction: CGPoint(x: dx/divisor,y:dy/divisor), blink: engine.blink, boop: engine.booping, phase: engine.phase, response: prefs.spring)
                        .frame(width: 58, height: min(28, prefs.height-10))
                    if !utilities.privacy && utilities.running { Text(String(format: "%02d:%02d", utilities.seconds/60, utilities.seconds%60)).font(.caption.monospacedDigit()).lineLimit(1) }
                    else if !utilities.privacy, let notice = utilities.notice { Text(notice).font(.caption2).lineLimit(1) }

                }
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)
                .frame(height: prefs.height)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white)
            .help(expanded ? "Collapse Blinko" : "Expand Blinko")
            .accessibilityLabel(expanded ? "Collapse Blinko" : "Expand Blinko")
            .accessibilityValue(expanded ? "Expanded" : "Collapsed")
            if expanded { UtilityPanel(model: utilities).frame(maxHeight: .infinity) }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.black, in: RoundedRectangle(cornerRadius: expanded ? 30 : prefs.height/2, style: .continuous))
        .clipShape(RoundedRectangle(cornerRadius: expanded ? 30 : prefs.height/2, style: .continuous))
        .overlay {
            if expanded {
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .strokeBorder(.white.opacity(0.12), lineWidth: 0.75)
                    .allowsHitTesting(false)
            }
        }
        .onHover { inside in if inside && prefs.hoverExpand && !expanded { resize(true) } }
        .onExitCommand { if expanded { resize(false) } }
        .gesture(DragGesture(minimumDistance: 8).onChanged { _ in if !expanded, prefs.mode == .floating, let event = NSApp.currentEvent { panel.performDrag(with: event) } })
        .dropDestination(for: URL.self) { urls, _ in guard !utilities.privacy else { return false }; utilities.addFiles(urls); resize(true); return !urls.isEmpty }
    }
    private func resize(_ open: Bool) {
        guard expanded != open else { return }
        let old = panel.frame
        let top = old.maxY
        let w = open ? min(480, panel.screen?.visibleFrame.width ?? 480) : prefs.width
        let h = open ? 324.0 : prefs.height
        let x = prefs.mode == .corner ? old.maxX-w : old.midX-w/2
        if open { expanded = true; panel.setFrame(CGRect(x:x,y:top-h,width:w,height:h), display:true, animate:true); panel.makeKey() }
        else { expanded = false; panel.setFrame(CGRect(x:x,y:top-h,width:w,height:h), display:true, animate:true); panel.resignKey() }
    }
}
@MainActor final class OverlayManager {
    let prefs: Preferences; let engine: EyePhysicsEngine
    let utilities: IslandUtilities
    private var panels: [NSPanel] = []
    init(_ prefs: Preferences, _ engine: EyePhysicsEngine, _ utilities: IslandUtilities) { self.prefs = prefs; self.engine = engine; self.utilities = utilities }
    func rebuild() {
        panels.forEach { $0.orderOut(nil); $0.contentView = nil }; panels.removeAll()
        guard prefs.visible else { return }
        for screen in NSScreen.screens {
            let id = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.uint32Value ?? 0
            let builtIn = CGDisplayIsBuiltin(id) != 0
            if prefs.target == .external && builtIn { continue }
            if prefs.target == .primary && screen != NSScreen.screens.first { continue }
            let hardware = screen.safeAreaInsets.top > 0 || screen.auxiliaryTopLeftArea != nil
            let w = prefs.width, h = prefs.height
            let x = prefs.mode == .corner ? screen.frame.maxX-w-16 : screen.frame.midX-w/2
            let top = prefs.mode == .automatic ? screen.frame.maxY-(hardware ? max(screen.safeAreaInsets.top, 24) : 0)-8 : screen.visibleFrame.maxY-12
            let panel = IslandPanel(contentRect: CGRect(x:x,y:top-h,width:w,height:h), styleMask: [.borderless,.nonactivatingPanel], backing: .buffered, defer: false)
            panel.isOpaque = false; panel.backgroundColor = .clear; panel.hasShadow = false; panel.level = .statusBar
            panel.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary,.stationary]; panel.hidesOnDeactivate = false; panel.ignoresMouseEvents = prefs.clickThrough; panel.isReleasedWhenClosed = false
            panel.contentView = NSHostingView(rootView: OverlayEyes(prefs: prefs, engine: engine, panel: panel, utilities: utilities)); panel.orderFrontRegardless(); panels.append(panel)
        }
    }
}
