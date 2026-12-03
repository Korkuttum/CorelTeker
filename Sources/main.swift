// CorelTeker: CorelDRAW (Mac) için Windows tarzı fare davranışı.
//  • CorelDRAW öndeyken tekerlek tek başına yakınlaştırır (Command eklenir).
//    Command + tekerlek ise sayfayı kaydırır.
//  • Orta tuşa (tekere) basılı tutup sürükleyince sayfa el aracı gibi kayar.
//  • Diğer uygulamalarda hiçbir şeye dokunmaz.
import Cocoa
import ApplicationServices

let coreldrawPrefix = "com.corel.coreldrawsuite"   // tüm sürümler (…2024.coreldraw vb.)
let myMarker: Int64 = 0x434F_524C                    // kendi ürettiğimiz olayları tanımak için
let panSpeed: Double = 1.0
let minStepGapNs: UInt64 = 15_000_000   // 15 ms'den sık gelen olaylar tek tık sayılır
let panZoomLockNs: UInt64 = 500_000_000  // pan bittikten sonra 0,5 sn zoom yok

final class State {
    var zoomEnabled = true
    var panEnabled = true
    var coreldrawFront = false
    var panning = false
    var panEndTime: CGEventTimestamp = 0
    var accX = 0.0, accY = 0.0
    var zoomLastTime: CGEventTimestamp = 0
    var tap: CFMachPort?
}
let state = State()
let privateSource = CGEventSource(stateID: .privateState)   // sistemin tuş durumunu kirletmesin
let debugLogPath = NSTemporaryDirectory() + "corelteker-debug.log"
let debugEnabled = false
let t0 = Date()
func debugLog(_ s: String) {
    guard debugEnabled else { return }
    let line = String(format: "%8.3f ", Date().timeIntervalSince(t0)) + s + "\n"
    if let h = FileHandle(forWritingAtPath: debugLogPath) { h.seekToEndOfFile(); h.write(line.data(using: .utf8)!); h.closeFile() }
    else { try? line.write(toFile: debugLogPath, atomically: true, encoding: .utf8) }
}

func isCorel(_ app: NSRunningApplication?) -> Bool {
    guard let id = app?.bundleIdentifier?.lowercased() else { return false }
    return id.hasPrefix(coreldrawPrefix) && id.hasSuffix("coreldraw")
}

func postPanScroll(dx: Double, dy: Double) {
    state.accX += dx * panSpeed
    state.accY += dy * panSpeed
    let ix = Int32(state.accX.rounded(.towardZero))
    let iy = Int32(state.accY.rounded(.towardZero))
    if ix == 0 && iy == 0 { return }
    state.accX -= Double(ix); state.accY -= Double(iy)
    guard let ev = CGEvent(scrollWheelEvent2Source: privateSource, units: .pixel,
                           wheelCount: 2, wheel1: iy, wheel2: ix, wheel3: 0) else { return }
    ev.setIntegerValueField(.eventSourceUserData, value: myMarker)
    ev.location = CGEvent(source: nil)?.location ?? .zero
    ev.flags = []
    ev.post(tap: .cgSessionEventTap)
}

// Klasik fare tekerleğinin tek "tık"ı: satır birimli, Command basılı, imlecin olduğu yerde.
func postZoomStep(_ dir: Int32, at loc: CGPoint) {
    guard let ev = CGEvent(scrollWheelEvent2Source: privateSource, units: .line,
                           wheelCount: 1, wheel1: dir, wheel2: 0, wheel3: 0) else { return }
    ev.setIntegerValueField(.eventSourceUserData, value: myMarker)
    ev.location = loc
    ev.flags = .maskCommand
    ev.post(tap: .cgSessionEventTap)
}

let callback: CGEventTapCallBack = { _, type, event, _ in
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        debugLog("TAP DISABLED type=\(type.rawValue) → yeniden açılıyor")
        if let t = state.tap { CGEvent.tapEnable(tap: t, enable: true) }
        return Unmanaged.passUnretained(event)
    }
    if event.getIntegerValueField(.eventSourceUserData) == myMarker {
        if type == .scrollWheel { debugLog("  own event passes flags=\(event.flags.rawValue)") }
        return Unmanaged.passUnretained(event)
    }
    // Ön plandaki uygulamayı her olayda canlı kontrol et (bildirime güvenme).
    let front = NSWorkspace.shared.frontmostApplication
    state.coreldrawFront = isCorel(front)
    guard state.coreldrawFront else {
        if type == .scrollWheel && debugEnabled {
            debugLog("PASS (front=\(front?.bundleIdentifier ?? "?")) dy=\(event.getDoubleValueField(.scrollWheelEventPointDeltaAxis1))")
        }
        state.panning = false
        return Unmanaged.passUnretained(event)
    }

    switch type {
    case .scrollWheel where state.zoomEnabled:
        let dy = event.getDoubleValueField(.scrollWheelEventPointDeltaAxis1)
        let dx = event.getDoubleValueField(.scrollWheelEventPointDeltaAxis2)
        let cont = event.getIntegerValueField(.scrollWheelEventIsContinuous)
        let ph = event.getIntegerValueField(.scrollWheelEventScrollPhase)
        let mph = event.getIntegerValueField(.scrollWheelEventMomentumPhase)
        let info = "dy=\(dy) dx=\(dx) cont=\(cont) ph=\(ph) mph=\(mph) flags=\(event.flags.rawValue) pid=\(event.getIntegerValueField(.eventSourceUnixProcessID))"
        // Not: "Command + tekerlek = kaydır" kaldırıldı. Kendi gönderdiğimiz Command'lı
        // olaylar sonraki tekerlek olaylarına sahte "Command" bulaştırıyor ve bu,
        // her ikinci tıkın kaydırmaya dönmesine yol açıyordu. Tekerlek her zaman yakınlaştırır.
        // Logi her tekerlek tıkı için tek olay gönderir (yavaşta ~13 px, hızlıda ~100 px).
        // Büyüklüğe bakmadan her olayı tek bir yakınlaştırma adımına çevir.
        event.flags.remove(.maskCommand)
        if dy == 0 { debugLog("SWALLOW-0 \(info)"); return nil }
        let now = event.timestamp
        // Tekere basılıyken (pan) ve bıraktıktan kısa süre sonra tekerlek dönmesini yok say:
        // basarken/bırakırken teker kolayca kayıyor.
        if state.panning || now &- state.panEndTime < panZoomLockNs {
            debugLog("SWALLOW-PAN \(info)"); return nil
        }
        if now &- state.zoomLastTime < minStepGapNs { debugLog("SWALLOW-FAST \(info)"); return nil }
        state.zoomLastTime = now
        debugLog("ZOOM \(dy > 0 ? "+" : "-") \(info)")
        postZoomStep(dy > 0 ? 1 : -1, at: event.location)
        return nil

    case .scrollWheel:
        debugLog("PASS (zoom off) dy=\(event.getDoubleValueField(.scrollWheelEventPointDeltaAxis1))")
        return Unmanaged.passUnretained(event)

    case .otherMouseDown where state.panEnabled
        && event.getIntegerValueField(.mouseEventButtonNumber) == 2:
        state.panning = true
        state.accX = 0; state.accY = 0
        return nil

    case .otherMouseDragged where state.panning:
        let dx = event.getDoubleValueField(.mouseEventDeltaX)
        let dy = event.getDoubleValueField(.mouseEventDeltaY)
        postPanScroll(dx: dx, dy: dy)
        return nil

    case .otherMouseUp where state.panning
        && event.getIntegerValueField(.mouseEventButtonNumber) == 2:
        state.panning = false
        state.panEndTime = event.timestamp
        return nil

    default:
        return Unmanaged.passUnretained(event)
    }
}

func installTap() -> Bool {
    let mask: CGEventMask =
        (1 << CGEventType.scrollWheel.rawValue) |
        (1 << CGEventType.otherMouseDown.rawValue) |
        (1 << CGEventType.otherMouseUp.rawValue) |
        (1 << CGEventType.otherMouseDragged.rawValue)
    guard let tap = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                                      options: .defaultTap, eventsOfInterest: mask,
                                      callback: callback, userInfo: nil) else { return false }
    state.tap = tap
    let src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
    CFRunLoopAddSource(CFRunLoopGetMain(), src, .commonModes)
    CGEvent.tapEnable(tap: tap, enable: true)
    return true
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var item: NSStatusItem!
    var zoomItem: NSMenuItem!
    var panItem: NSMenuItem!
    var statusLine: NSMenuItem!

    func applicationDidFinishLaunching(_ n: Notification) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = NSImage(systemSymbolName: "computermouse", accessibilityDescription: "CorelTeker")
        let menu = NSMenu()
        statusLine = NSMenuItem(title: "CorelTeker başlıyor…", action: nil, keyEquivalent: "")
        menu.addItem(statusLine)
        menu.addItem(.separator())
        zoomItem = NSMenuItem(title: "Tekerlek = yakınlaştır", action: #selector(toggleZoom), keyEquivalent: "")
        zoomItem.target = self; zoomItem.state = .on
        panItem = NSMenuItem(title: "Tekere basıp sürükle = sayfayı kaydır", action: #selector(togglePan), keyEquivalent: "")
        panItem.target = self; panItem.state = .on
        menu.addItem(zoomItem); menu.addItem(panItem)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "CorelTeker'den çık", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quit)
        item.menu = menu

        // Simge sadece CorelDRAW açıkken görünsün.
        let updateVisibility: () -> Void = { [weak self] in
            self?.item.isVisible = NSWorkspace.shared.runningApplications.contains { isCorel($0) }
        }
        updateVisibility()
        for name in [NSWorkspace.didLaunchApplicationNotification, NSWorkspace.didTerminateApplicationNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(forName: name, object: nil, queue: .main) { _ in
                updateVisibility()
            }
        }

        state.coreldrawFront = isCorel(NSWorkspace.shared.frontmostApplication)
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            state.coreldrawFront = isCorel(app)
            if !state.coreldrawFront && state.panning { state.panning = false }
        }

        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(opts)
        tryStart()
    }

    func tryStart() {
        if AXIsProcessTrusted() && installTap() {
            statusLine.title = "CorelTeker çalışıyor"
            return
        }
        statusLine.title = "İzin bekleniyor (Erişilebilirlik)"
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in self?.tryStart() }
    }

    @objc func toggleZoom() {
        state.zoomEnabled.toggle(); zoomItem.state = state.zoomEnabled ? .on : .off
    }
    @objc func togglePan() {
        state.panEnabled.toggle(); panItem.state = state.panEnabled ? .on : .off
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
