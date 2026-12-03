// CorelTeker uygulama ikonu: 1024x1024 PNG üretir.
// Kullanım: swift make_icon.swift cikti.png
import AppKit

let S: CGFloat = 1024
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "icon_1024.png"

let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> NSColor {
    NSColor(deviceRed: r/255, green: g/255, blue: b/255, alpha: a)
}

// ---- Arka plan: macOS tarzı yuvarlatılmış kare (824 px, kenarlarda 100 px boşluk) ----
let tile = NSRect(x: 100, y: 100, width: 824, height: 824)
let tilePath = NSBezierPath(roundedRect: tile, xRadius: 186, yRadius: 186)

// Yumuşak gölge
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -14), blur: 36, color: NSColor.black.withAlphaComponent(0.35).cgColor)
rgb(20, 24, 40).setFill(); tilePath.fill()
ctx.restoreGState()

// Gradyan: koyu lacivertten mor-maviye
ctx.saveGState()
tilePath.addClip()
NSGradient(colors: [rgb(18, 22, 48), rgb(44, 40, 112), rgb(86, 70, 200)],
           atLocations: [0, 0.55, 1], colorSpace: .deviceRGB)!
    .draw(in: tile, angle: 70)
// Üstten hafif parlama
NSGradient(colors: [NSColor.white.withAlphaComponent(0.16), NSColor.white.withAlphaComponent(0)])!
    .draw(in: NSRect(x: 100, y: 560, width: 824, height: 364), angle: -90)
// Arka planda ince yakınlaştırma halkaları (zoom hissi)
let center = NSPoint(x: 512, y: 600)
for (i, r) in [150.0, 235.0, 330.0, 440.0].enumerated() {
    let ring = NSBezierPath(ovalIn: NSRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
    ring.lineWidth = 3
    NSColor.white.withAlphaComponent(0.10 - CGFloat(i) * 0.02).setStroke()
    ring.stroke()
}
ctx.restoreGState()

// İnce iç kenar çizgisi
let rim = NSBezierPath(roundedRect: tile.insetBy(dx: 2, dy: 2), xRadius: 184, yRadius: 184)
rim.lineWidth = 4
NSColor.white.withAlphaComponent(0.10).setStroke(); rim.stroke()

// ---- Fare gövdesi ----
let mouseRect = NSRect(x: 512 - 165, y: 210, width: 330, height: 500)
let body = NSBezierPath(roundedRect: mouseRect, xRadius: 165, yRadius: 165)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -18), blur: 40, color: NSColor.black.withAlphaComponent(0.45).cgColor)
rgb(240, 242, 250).setFill(); body.fill()
ctx.restoreGState()
ctx.saveGState()
body.addClip()
NSGradient(colors: [rgb(255, 255, 255), rgb(214, 218, 236)])!.draw(in: mouseRect, angle: -90)
// Tuş ayrım çizgileri
let split = NSBezierPath()
split.move(to: NSPoint(x: 512, y: 710)); split.line(to: NSPoint(x: 512, y: 520))
split.move(to: NSPoint(x: 347, y: 520))
split.curve(to: NSPoint(x: 677, y: 520), controlPoint1: NSPoint(x: 440, y: 500), controlPoint2: NSPoint(x: 584, y: 500))
split.lineWidth = 6
rgb(170, 176, 204).setStroke(); split.stroke()
ctx.restoreGState()

// ---- Tekerlek (vurgulu, turuncu) ----
let wheel = NSRect(x: 512 - 34, y: 540, width: 68, height: 130)
let wheelPath = NSBezierPath(roundedRect: wheel, xRadius: 34, yRadius: 34)
ctx.saveGState()
ctx.setShadow(offset: .zero, blur: 30, color: rgb(255, 150, 60, 0.9).cgColor)
rgb(255, 140, 50).setFill(); wheelPath.fill()
ctx.restoreGState()
ctx.saveGState(); wheelPath.addClip()
NSGradient(colors: [rgb(255, 196, 90), rgb(255, 112, 40)])!.draw(in: wheel, angle: -90)
for y in stride(from: wheel.minY + 22, to: wheel.maxY - 14, by: 22) {
    let g = NSBezierPath(); g.move(to: NSPoint(x: wheel.minX + 14, y: y)); g.line(to: NSPoint(x: wheel.maxX - 14, y: y))
    g.lineWidth = 5; NSColor.white.withAlphaComponent(0.45).setStroke(); g.stroke()
}
ctx.restoreGState()

// ---- Büyüteç rozeti (sağ alt) ----
let lensC = NSPoint(x: 690, y: 330)
let lensR: CGFloat = 112
// sap
let handle = NSBezierPath()
handle.move(to: NSPoint(x: lensC.x + lensR * 0.68, y: lensC.y - lensR * 0.68))
handle.line(to: NSPoint(x: lensC.x + lensR * 1.42, y: lensC.y - lensR * 1.42))
handle.lineWidth = 46; handle.lineCapStyle = .round
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: NSColor.black.withAlphaComponent(0.45).cgColor)
rgb(255, 130, 45).setStroke(); handle.stroke()
// cam
let lens = NSBezierPath(ovalIn: NSRect(x: lensC.x - lensR, y: lensC.y - lensR, width: lensR * 2, height: lensR * 2))
rgb(30, 30, 70).setFill(); lens.fill()
ctx.restoreGState()
ctx.saveGState(); lens.addClip()
NSGradient(colors: [rgb(120, 110, 255, 0.95), rgb(50, 44, 140, 0.95)])!
    .draw(in: NSRect(x: lensC.x - lensR, y: lensC.y - lensR, width: lensR * 2, height: lensR * 2), angle: -60)
ctx.restoreGState()
lens.lineWidth = 26
NSGradient(colors: [rgb(255, 196, 90), rgb(255, 112, 40)])!.draw(in: NSRect(x: 0, y: 0, width: 1, height: 1), angle: 0) // no-op
rgb(255, 160, 60).setStroke(); lens.stroke()
// "+" işareti
let plus = NSBezierPath()
plus.move(to: NSPoint(x: lensC.x - 52, y: lensC.y)); plus.line(to: NSPoint(x: lensC.x + 52, y: lensC.y))
plus.move(to: NSPoint(x: lensC.x, y: lensC.y - 52)); plus.line(to: NSPoint(x: lensC.x, y: lensC.y + 52))
plus.lineWidth = 26; plus.lineCapStyle = .round
NSColor.white.setStroke(); plus.stroke()

NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("ok \(out)")
