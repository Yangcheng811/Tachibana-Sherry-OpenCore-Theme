import Foundation
import AppKit
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

let baseDir = "/Users/yc/.gemini/antigravity/scratch/oc-theme-sherry"
let themeDir = "\(baseDir)/TachibanaSherry"
let artifactPreviewPath = "/Users/yc/.gemini/antigravity/brain/f3a7d3cd-ed37-49db-97d1-95ea838c3a3a/sherry_oc_preview.png"
let artifactSheetPath = "/Users/yc/.gemini/antigravity/brain/f3a7d3cd-ed37-49db-97d1-95ea838c3a3a/sherry_icons_sheet.png"

try? FileManager.default.createDirectory(atPath: themeDir, withIntermediateDirectories: true)

let cs = CGColorSpace(name: CGColorSpace.sRGB)!

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    CGColor(srgbRed: r/255.0, green: g/255.0, blue: b/255.0, alpha: a)
}

func nsColor(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> NSColor {
    NSColor(srgbRed: r/255.0, green: g/255.0, blue: b/255.0, alpha: a)
}

func pngData(from img: CGImage) -> Data {
    let data = NSMutableData()
    guard let dest = CGImageDestinationCreateWithData(data as CFMutableData, UTType.png.identifier as CFString, 1, nil) else {
        fatalError("PNG dest failed")
    }
    CGImageDestinationAddImage(dest, img, nil)
    CGImageDestinationFinalize(dest)
    return data as Data
}

func savePNG(_ img: CGImage, to path: String) {
    try! pngData(from: img).write(to: URL(fileURLWithPath: path))
}

func writeICNS(name: String, img1x: CGImage, img2x: CGImage) {
    let d1 = pngData(from: img1x)
    let d2 = pngData(from: img2x)
    var out = Data()
    func appendU32(_ v: UInt32) {
        var be = v.bigEndian
        out.append(Data(bytes: &be, count: 4))
    }
    let totalLen = UInt32(8 + 8 + d1.count + 8 + d2.count)
    out.append(contentsOf: "icns".utf8)
    appendU32(totalLen)
    out.append(contentsOf: "ic07".utf8)
    appendU32(UInt32(8 + d1.count))
    out.append(d1)
    out.append(contentsOf: "ic13".utf8)
    appendU32(UInt32(8 + d2.count))
    out.append(d2)
    let path = "\(themeDir)/\(name).icns"
    try! out.write(to: URL(fileURLWithPath: path))
}

func render(w: Int, h: Int, _ draw: (CGContext, CGFloat, CGFloat) -> Void) -> CGImage {
    let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                        bytesPerRow: w * 4, space: cs,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    ctx.interpolationQuality = .high
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)
    draw(ctx, CGFloat(w), CGFloat(h))
    return ctx.makeImage()!
}

func resize(_ img: CGImage, w: Int, h: Int) -> CGImage {
    render(w: w, h: h) { ctx, fw, fh in
        ctx.draw(img, in: CGRect(x: 0, y: 0, width: fw, height: fh))
    }
}

// Load authentic Apple logo CGPath once
let appleGlyphPath: CGPath = {
    let ctFont = CTFontCreateWithName("SF Pro Display" as CFString, 200.0, nil)
    var unichar: UniChar = 0xF8FF
    var glyph: CGGlyph = 0
    CTFontGetGlyphsForCharacters(ctFont, &unichar, &glyph, 1)
    return CTFontCreatePathForGlyph(ctFont, glyph, nil)!
}()

func drawSparkle(_ ctx: CGContext, cx: CGFloat, cy: CGFloat, r: CGFloat, color: CGColor) {
    ctx.saveGState()
    let p = CGMutablePath()
    p.move(to: CGPoint(x: cx, y: cy + r))
    p.addQuadCurve(to: CGPoint(x: cx + r, y: cy), control: CGPoint(x: cx + r*0.2, y: cy + r*0.2))
    p.addQuadCurve(to: CGPoint(x: cx, y: cy - r), control: CGPoint(x: cx + r*0.2, y: cy - r*0.2))
    p.addQuadCurve(to: CGPoint(x: cx - r, y: cy), control: CGPoint(x: cx - r*0.2, y: cy - r*0.2))
    p.addQuadCurve(to: CGPoint(x: cx, y: cy + r), control: CGPoint(x: cx - r*0.2, y: cy + r*0.2))
    p.closeSubpath()
    ctx.setFillColor(color)
    ctx.addPath(p)
    ctx.fillPath()
    ctx.restoreGState()
}

// Shared unified anime frosted card base for 256x256 OS/Tool icons (crisp separation on airy #EEF4FB bg!)
func drawOSCardBase(_ ctx: CGContext, size: CGFloat, accentTop: CGColor = rgb(252, 254, 255), accentBot: CGColor = rgb(222, 238, 255), borderColor: CGColor = rgb(94, 156, 236), externalBadge: Bool = false) {
    let margin = size * 0.105
    let cardRect = CGRect(x: margin, y: margin, width: size - margin*2, height: size - margin*2)
    let radius = size * 0.21
    let cardPath = CGPath(roundedRect: cardRect, cornerWidth: radius, cornerHeight: radius, transform: nil)

    // Clean soft sky-blue drop shadow so icon cards float crisply off the #EEF4FB sky canvas
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -size*0.028), blur: size*0.065, color: rgb(56, 114, 206, 0.30))
    ctx.addPath(cardPath)
    ctx.setFillColor(rgb(245, 250, 255))
    ctx.fillPath()
    ctx.restoreGState()

    // Gradient fill
    ctx.saveGState()
    ctx.addPath(cardPath)
    ctx.clip()
    let grad = CGGradient(colorsSpace: cs, colors: [accentTop, accentBot] as CFArray, locations: [0.0, 1.0])!
    ctx.drawLinearGradient(grad, start: CGPoint(x: cardRect.midX, y: cardRect.maxY),
                           end: CGPoint(x: cardRect.midX, y: cardRect.minY), options: [])

    // Subtle top specular white sheen
    ctx.setFillColor(rgb(255, 255, 255, 0.55))
    ctx.fillEllipse(in: CGRect(x: cardRect.minX - cardRect.width*0.1,
                               y: cardRect.midY + cardRect.height*0.18,
                               width: cardRect.width*1.2, height: cardRect.height*0.55))

    // Subtle bottom lemon-yellow accent bar inside card
    ctx.setFillColor(rgb(255, 243, 146, 0.85))
    ctx.fill(CGRect(x: cardRect.minX, y: cardRect.minY, width: cardRect.width, height: size * 0.032))
    ctx.restoreGState()

    // Crisp outer border
    ctx.saveGState()
    ctx.addPath(cardPath)
    ctx.setStrokeColor(borderColor)
    ctx.setLineWidth(size * 0.018)
    ctx.strokePath()
    ctx.restoreGState()

    // Cute lemon-yellow sparkle at top-right corner
    drawSparkle(ctx, cx: cardRect.maxX - size*0.095, cy: cardRect.maxY - size*0.095, r: size*0.048, color: rgb(255, 232, 102, 0.95))

    // Optional external USB badge (bottom-right pill)
    if externalBadge {
        let br = size * 0.145
        let bx = cardRect.maxX - br * 0.65
        let by = cardRect.minY + br * 0.65
        ctx.saveGState()
        ctx.setFillColor(rgb(255, 243, 146))
        ctx.fillEllipse(in: CGRect(x: bx - br, y: by - br, width: br*2, height: br*2))
        ctx.setStrokeColor(rgb(66, 134, 228))
        ctx.setLineWidth(size * 0.016)
        ctx.strokeEllipse(in: CGRect(x: bx - br, y: by - br, width: br*2, height: br*2))
        // Simple crisp USB trident symbol
        ctx.setStrokeColor(rgb(56, 118, 212))
        ctx.setLineWidth(size * 0.018)
        ctx.setLineCap(.round)
        ctx.move(to: CGPoint(x: bx, y: by - br*0.45))
        ctx.addLine(to: CGPoint(x: bx, y: by + br*0.48))
        ctx.move(to: CGPoint(x: bx, y: by - br*0.1))
        ctx.addLine(to: CGPoint(x: bx - br*0.35, y: by + br*0.18))
        ctx.move(to: CGPoint(x: bx, y: by - br*0.1))
        ctx.addLine(to: CGPoint(x: bx + br*0.35, y: by + br*0.18))
        ctx.strokePath()
        ctx.restoreGState()
    }
}

func drawAppleLogoIn(_ ctx: CGContext, cx: CGFloat, cy: CGFloat, height: CGFloat, topColor: CGColor, botColor: CGColor) {
    let bbox = appleGlyphPath.boundingBoxOfPath
    let sc = height / bbox.height
    ctx.saveGState()
    ctx.translateBy(x: cx, y: cy)
    ctx.scaleBy(x: sc, y: sc)
    ctx.translateBy(x: -bbox.midX, y: -bbox.midY)
    ctx.addPath(appleGlyphPath)
    ctx.clip()
    let grad = CGGradient(colorsSpace: cs, colors: [topColor, botColor] as CFArray, locations: [0.0, 1.0])!
    ctx.drawLinearGradient(grad, start: CGPoint(x: bbox.midX, y: bbox.maxY),
                           end: CGPoint(x: bbox.midX, y: bbox.minY), options: [])
    ctx.restoreGState()
}

// 1. Background.icns (from bg_sherry_macos_2560x1600.png)
let bgSrc = CGImageSourceCreateWithURL(URL(fileURLWithPath: "\(baseDir)/bg_sherry_macos_2560x1600.png") as CFURL, nil)!
let bg2x = CGImageSourceCreateImageAtIndex(bgSrc, 0, nil)!
let bg1x = resize(bg2x, w: 1280, h: 800)
writeICNS(name: "Background", img1x: bg1x, img2x: bg2x)
print("Packed Background.icns")

// Helper to pack any icon rendered at 2x and cleanly downscaled to 1x
var previewIcons = [String: CGImage]()
func makeIcon(_ name: String, w1: Int, h1: Int, w2: Int, h2: Int, draw2x: (CGContext, CGFloat, CGFloat) -> Void) {
    let img2 = render(w: w2, h: h2, draw2x)
    let img1 = (w1 == w2 && h1 == h2) ? img2 : resize(img2, w: w1, h: h1)
    writeICNS(name: name, img1x: img1, img2x: img2)
    previewIcons[name] = img2
}

// 2. Selected.icns (144x144 / 288x288) — crisp luminous sky+lavender+lemon ring that pops on light #EEF4FB!
makeIcon("Selected", w1: 144, h1: 144, w2: 288, h2: 288) { ctx, w, h in
    let pad: CGFloat = 10
    let rect = CGRect(x: pad, y: pad, width: w - pad*2, height: h - pad*2)
    let rPath = CGPath(roundedRect: rect, cornerWidth: 54, cornerHeight: 54, transform: nil)

    // Soft sky-blue cushion fill (echoing select_c.png #CFE5FF)
    ctx.saveGState()
    ctx.addPath(rPath)
    ctx.setFillColor(rgb(186, 218, 255, 0.45))
    ctx.fillPath()
    ctx.restoreGState()

    // Outer crisp sky-royal-blue ring so the lemon-yellow border has high contrast on #EEF4FB
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -3), blur: 10, color: rgb(72, 134, 224, 0.28))
    ctx.addPath(rPath)
    ctx.setStrokeColor(rgb(82, 146, 236, 0.95))
    ctx.setLineWidth(9.0)
    ctx.strokePath()
    ctx.restoreGState()

    // Inner bright lemon-yellow accent ring (#FFF392)
    let inRect = rect.insetBy(dx: 5.5, dy: 5.5)
    let inPath = CGPath(roundedRect: inRect, cornerWidth: 48, cornerHeight: 48, transform: nil)
    ctx.addPath(inPath)
    ctx.setStrokeColor(rgb(255, 243, 146, 0.98))
    ctx.setLineWidth(4.5)
    ctx.strokePath()

    // Cute lavender corner sparkles
    drawSparkle(ctx, cx: rect.minX + 24, cy: rect.maxY - 24, r: 11, color: rgb(155, 112, 255, 0.95))
    drawSparkle(ctx, cx: rect.maxX - 24, cy: rect.minY + 24, r: 11, color: rgb(155, 112, 255, 0.95))
}

// 3. Apple.icns (128x128 / 256x256)
makeIcon("Apple", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in
    drawOSCardBase(ctx, size: w)
    drawAppleLogoIn(ctx, cx: w/2, cy: h/2 + 4, height: w * 0.46,
                    topColor: rgb(96, 164, 248), botColor: rgb(46, 110, 212))
}

// 4. HardDrive.icns (128x128 / 256x256) — Apple logo + subtle sleek SSD indicator bar (works even when Flavour off!)
makeIcon("HardDrive", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in
    drawOSCardBase(ctx, size: w)
    drawAppleLogoIn(ctx, cx: w/2, cy: h/2 + 12, height: w * 0.40,
                    topColor: rgb(96, 164, 248), botColor: rgb(46, 110, 212))
    // Sleek drive slot bar at bottom of card
    let pill = CGRect(x: w*0.33, y: h*0.195, width: w*0.34, height: h*0.048)
    let pp = CGPath(roundedRect: pill, cornerWidth: 6, cornerHeight: 6, transform: nil)
    ctx.addPath(pp)
    ctx.setFillColor(rgb(96, 158, 238, 0.85))
    ctx.fillPath()
    ctx.setFillColor(rgb(255, 243, 146))
    ctx.fillEllipse(in: CGRect(x: pill.maxX - 13, y: pill.midY - 3.5, width: 7, height: 7))
}

// 5. ExtHardDrive.icns (128x128 / 256x256)
makeIcon("ExtHardDrive", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in
    drawOSCardBase(ctx, size: w, externalBadge: true)
    drawAppleLogoIn(ctx, cx: w/2, cy: h/2 + 10, height: w * 0.39,
                    topColor: rgb(96, 164, 248), botColor: rgb(46, 110, 212))
}

// 6. Windows.icns (128x128 / 256x256)
makeIcon("Windows", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in
    drawOSCardBase(ctx, size: w)
    let tileSize: CGFloat = 46
    let gap: CGFloat = 9
    let total = tileSize * 2 + gap
    let ox = (w - total) / 2
    let oy = (h - total) / 2 + 2
    let tiles = [
        (CGRect(x: ox, y: oy + tileSize + gap, width: tileSize, height: tileSize), rgb(96, 174, 252)),
        (CGRect(x: ox + tileSize + gap, y: oy + tileSize + gap, width: tileSize, height: tileSize), rgb(74, 152, 244)),
        (CGRect(x: ox, y: oy, width: tileSize, height: tileSize), rgb(64, 138, 236)),
        (CGRect(x: ox + tileSize + gap, y: oy, width: tileSize, height: tileSize), rgb(46, 114, 218))
    ]
    for (r, col) in tiles {
        let p = CGPath(roundedRect: r, cornerWidth: 8, cornerHeight: 8, transform: nil)
        ctx.addPath(p)
        ctx.setFillColor(col)
        ctx.fillPath()
    }
}

// 7. AppleRecv.icns & ExtAppleRecv.icns (Recovery: lavender-sky ring + mini Apple)
func drawRecoveryGlyph(_ ctx: CGContext, w: CGFloat, h: CGFloat, ext: Bool) {
    drawOSCardBase(ctx, size: w, accentTop: rgb(249, 247, 255), accentBot: rgb(224, 220, 255),
                   borderColor: rgb(155, 112, 255), externalBadge: ext)
    // Circular recovery arrow ring
    let cx = w/2, cy = h/2 + 2, r = w * 0.255
    ctx.saveGState()
    ctx.setStrokeColor(rgb(142, 102, 245))
    ctx.setLineWidth(11)
    ctx.setLineCap(.round)
    ctx.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: 0.45, endAngle: .pi * 1.92, clockwise: false)
    ctx.strokePath()
    // Arrowhead
    let ax = cx + r * cos(0.45), ay = cy + r * sin(0.45)
    let arrow = CGMutablePath()
    arrow.move(to: CGPoint(x: ax + 14, y: ay + 2))
    arrow.addLine(to: CGPoint(x: ax - 11, y: ay + 14))
    arrow.addLine(to: CGPoint(x: ax - 6, y: ay - 13))
    arrow.closeSubpath()
    ctx.setFillColor(rgb(142, 102, 245))
    ctx.addPath(arrow)
    ctx.fillPath()
    ctx.restoreGState()

    drawAppleLogoIn(ctx, cx: cx, cy: cy + 2, height: w * 0.26,
                    topColor: rgb(116, 152, 248), botColor: rgb(142, 102, 245))
}
makeIcon("AppleRecv", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in drawRecoveryGlyph(ctx, w: w, h: h, ext: false) }
makeIcon("ExtAppleRecv", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in drawRecoveryGlyph(ctx, w: w, h: h, ext: true) }

// 8. AppleTM.icns & ExtAppleTM.icns (Time Machine clock)
func drawTMGlyph(_ ctx: CGContext, w: CGFloat, h: CGFloat, ext: Bool) {
    drawOSCardBase(ctx, size: w, externalBadge: ext)
    let cx = w/2, cy = h/2 + 2, r = w * 0.245
    ctx.saveGState()
    ctx.setStrokeColor(rgb(64, 134, 232))
    ctx.setLineWidth(11)
    ctx.setLineCap(.round)
    ctx.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: .pi * 0.15, endAngle: .pi * 1.72, clockwise: false)
    ctx.strokePath()
    // Clock hands
    ctx.setStrokeColor(rgb(138, 100, 242))
    ctx.setLineWidth(9)
    ctx.move(to: CGPoint(x: cx, y: cy + r*0.56))
    ctx.addLine(to: CGPoint(x: cx, y: cy))
    ctx.addLine(to: CGPoint(x: cx + r*0.44, y: cy - r*0.22))
    ctx.strokePath()
    ctx.restoreGState()
}
makeIcon("AppleTM", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in drawTMGlyph(ctx, w: w, h: h, ext: false) }
makeIcon("ExtAppleTM", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in drawTMGlyph(ctx, w: w, h: h, ext: true) }

// 9. ResetNVRAM.icns & Tool.icns (Sparkling Reset/Gear badge in lavender-sky theme)
func drawResetOrTool(_ ctx: CGContext, w: CGFloat, h: CGFloat, isReset: Bool) {
    drawOSCardBase(ctx, size: w, accentTop: rgb(252, 250, 255), accentBot: rgb(224, 232, 255),
                   borderColor: isReset ? rgb(155, 112, 255) : rgb(120, 178, 242))
    let cx = w/2, cy = h/2 + 2
    if isReset {
        // Double curved refresh arrows + center star (magic reset!)
        let r = w * 0.24
        ctx.saveGState()
        ctx.setStrokeColor(rgb(136, 98, 242))
        ctx.setLineWidth(11)
        ctx.setLineCap(.round)
        ctx.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: 0.25, endAngle: .pi - 0.35, clockwise: false)
        ctx.strokePath()
        ctx.setStrokeColor(rgb(66, 134, 232))
        ctx.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: .pi + 0.25, endAngle: .pi * 2 - 0.35, clockwise: false)
        ctx.strokePath()
        // Center star
        drawSparkle(ctx, cx: cx, cy: cy, r: 24, color: rgb(255, 224, 78))
        ctx.restoreGState()
    } else {
        // Gear + wrench stylized emblem
        let rOut: CGFloat = 52, rIn: CGFloat = 34
        let gear = CGMutablePath()
        let teeth = 8
        for i in 0..<(teeth * 2) {
            let a = CGFloat(i) * .pi / CGFloat(teeth)
            let rad = (i % 2 == 0) ? rOut : (rOut - 13)
            let pt = CGPoint(x: cx + rad * cos(a), y: cy + rad * sin(a))
            if i == 0 { gear.move(to: pt) } else { gear.addLine(to: pt) }
        }
        gear.closeSubpath()
        ctx.addPath(gear)
        ctx.setFillColor(rgb(72, 140, 235))
        ctx.fillPath()
        ctx.setFillColor(rgb(238, 246, 255))
        ctx.fillEllipse(in: CGRect(x: cx - rIn*0.62, y: cy - rIn*0.62, width: rIn*1.24, height: rIn*1.24))
        drawSparkle(ctx, cx: cx, cy: cy, r: 14, color: rgb(155, 112, 255))
    }
}
makeIcon("ResetNVRAM", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in drawResetOrTool(ctx, w: w, h: h, isReset: true) }
makeIcon("Tool", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in drawResetOrTool(ctx, w: w, h: h, isReset: false) }

// 10. FirmwareSettings.icns (UEFI chip + sky gear)
makeIcon("FirmwareSettings", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in
    drawOSCardBase(ctx, size: w)
    let cx = w/2, cy = h/2 + 2
    let chip = CGRect(x: cx - 44, y: cy - 44, width: 88, height: 88)
    let cp = CGPath(roundedRect: chip, cornerWidth: 16, cornerHeight: 16, transform: nil)
    ctx.setStrokeColor(rgb(70, 138, 232))
    ctx.setLineWidth(7)
    ctx.setLineCap(.round)
    for off in [-24.0, 0.0, 24.0] as [CGFloat] {
        ctx.move(to: CGPoint(x: cx + off, y: chip.maxY)); ctx.addLine(to: CGPoint(x: cx + off, y: chip.maxY + 14))
        ctx.move(to: CGPoint(x: cx + off, y: chip.minY)); ctx.addLine(to: CGPoint(x: cx + off, y: chip.minY - 14))
        ctx.move(to: CGPoint(x: chip.minX, y: cy + off)); ctx.addLine(to: CGPoint(x: chip.minX - 14, y: cy + off))
        ctx.move(to: CGPoint(x: chip.maxX, y: cy + off)); ctx.addLine(to: CGPoint(x: chip.maxX + 14, y: cy + off))
    }
    ctx.strokePath()
    ctx.addPath(cp)
    ctx.setFillColor(rgb(64, 134, 232))
    ctx.fillPath()
    drawSparkle(ctx, cx: cx, cy: cy, r: 22, color: rgb(255, 243, 146))
}

// 11. Shell.icns (Navy mini terminal with >_ prompt)
makeIcon("Shell", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in
    drawOSCardBase(ctx, size: w)
    let term = CGRect(x: 56, y: 66, width: 144, height: 118)
    let tp = CGPath(roundedRect: term, cornerWidth: 18, cornerHeight: 18, transform: nil)
    ctx.addPath(tp)
    ctx.setFillColor(rgb(44, 72, 126))
    ctx.fillPath()
    ctx.setStrokeColor(rgb(255, 243, 146))
    ctx.setLineWidth(9)
    ctx.setLineCap(.round); ctx.setLineJoin(.round)
    ctx.move(to: CGPoint(x: 84, y: 146))
    ctx.addLine(to: CGPoint(x: 114, y: 124))
    ctx.addLine(to: CGPoint(x: 84, y: 102))
    ctx.move(to: CGPoint(x: 128, y: 102))
    ctx.addLine(to: CGPoint(x: 168, y: 102))
    ctx.strokePath()
}

// 12. OpticalDrive.icns, NetworkBoot.icns, Linux.icns
makeIcon("OpticalDrive", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in
    drawOSCardBase(ctx, size: w)
    let cx = w/2, cy = h/2 + 2
    ctx.setFillColor(rgb(82, 152, 242))
    ctx.fillEllipse(in: CGRect(x: cx - 58, y: cy - 58, width: 116, height: 116))
    ctx.setFillColor(rgb(236, 246, 255))
    ctx.fillEllipse(in: CGRect(x: cx - 18, y: cy - 18, width: 36, height: 36))
    ctx.setStrokeColor(rgb(255, 243, 146))
    ctx.setLineWidth(5)
    ctx.strokeEllipse(in: CGRect(x: cx - 24, y: cy - 24, width: 48, height: 48))
}

makeIcon("NetworkBoot", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in
    drawOSCardBase(ctx, size: w)
    let cx = w/2, cy = h/2 + 2, r: CGFloat = 54
    ctx.setStrokeColor(rgb(64, 134, 232))
    ctx.setLineWidth(7)
    ctx.strokeEllipse(in: CGRect(x: cx - r, y: cy - r, width: r*2, height: r*2))
    ctx.strokeEllipse(in: CGRect(x: cx - r*0.5, y: cy - r, width: r, height: r*2))
    ctx.move(to: CGPoint(x: cx - r, y: cy)); ctx.addLine(to: CGPoint(x: cx + r, y: cy))
    ctx.move(to: CGPoint(x: cx - r*0.86, y: cy + r*0.48)); ctx.addLine(to: CGPoint(x: cx + r*0.86, y: cy + r*0.48))
    ctx.move(to: CGPoint(x: cx - r*0.86, y: cy - r*0.48)); ctx.addLine(to: CGPoint(x: cx + r*0.86, y: cy - r*0.48))
    ctx.strokePath()
}

makeIcon("Linux", w1: 128, h1: 128, w2: 256, h2: 256) { ctx, w, h in
    drawOSCardBase(ctx, size: w)
    // Cute minimalist sky-blue star emblem (homage to original Fedora/Linux roots)
    let cx = w/2, cy = h/2 + 2, r: CGFloat = 56
    let p = CGMutablePath()
    for i in 0..<10 {
        let a = CGFloat(i) * .pi / 5.0 + .pi/2
        let rad = (i % 2 == 0) ? r : r * 0.46
        let pt = CGPoint(x: cx + rad * cos(a), y: cy + rad * sin(a))
        if i == 0 { p.move(to: pt) } else { p.addLine(to: pt) }
    }
    p.closeSubpath()
    ctx.addPath(p)
    ctx.setFillColor(rgb(68, 136, 234))
    ctx.fillPath()
}

// 13. Selector.icns (40x40 / 80x80) — Bright lemon-yellow circle with crisp sky-blue ring + upward arrow!
makeIcon("Selector", w1: 40, h1: 40, w2: 80, h2: 80) { ctx, w, h in
    let rect = CGRect(x: 6, y: 6, width: w - 12, height: h - 12)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -2), blur: 6, color: rgb(52, 108, 200, 0.32))
    ctx.setFillColor(rgb(255, 243, 146))
    ctx.fillEllipse(in: rect)
    ctx.restoreGState()
    ctx.setStrokeColor(rgb(76, 142, 234))
    ctx.setLineWidth(4.5)
    ctx.strokeEllipse(in: rect)

    ctx.setStrokeColor(rgb(48, 112, 214))
    ctx.setLineWidth(7.0)
    ctx.setLineCap(.round); ctx.setLineJoin(.round)
    ctx.move(to: CGPoint(x: w/2, y: 22))
    ctx.addLine(to: CGPoint(x: w/2, y: 56))
    ctx.move(to: CGPoint(x: w/2 - 15, y: 42))
    ctx.addLine(to: CGPoint(x: w/2, y: 57))
    ctx.addLine(to: CGPoint(x: w/2 + 15, y: 42))
    ctx.strokePath()
}

// 14. SetDefault.icns (40x40 / 80x80) — Lavender-yellow star-arrow badge for Ctrl+Enter default boot
makeIcon("SetDefault", w1: 40, h1: 40, w2: 80, h2: 80) { ctx, w, h in
    let rect = CGRect(x: 6, y: 6, width: w - 12, height: h - 12)
    ctx.setFillColor(rgb(155, 112, 255))
    ctx.fillEllipse(in: rect)
    ctx.setStrokeColor(rgb(255, 243, 146))
    ctx.setLineWidth(4)
    ctx.strokeEllipse(in: rect)
    drawSparkle(ctx, cx: w/2, cy: h/2, r: 22, color: rgb(255, 243, 146))
}

// 15. Left.icns & Right.icns (40x40 / 80x80)
func drawArrowBtn(_ ctx: CGContext, w: CGFloat, h: CGFloat, dirRight: Bool) {
    let rect = CGRect(x: 6, y: 6, width: w - 12, height: h - 12)
    ctx.setFillColor(rgb(238, 246, 255, 0.92))
    ctx.fillEllipse(in: rect)
    ctx.setStrokeColor(rgb(96, 158, 238))
    ctx.setLineWidth(3.5)
    ctx.strokeEllipse(in: rect)

    ctx.setStrokeColor(rgb(54, 118, 218))
    ctx.setLineWidth(7)
    ctx.setLineCap(.round); ctx.setLineJoin(.round)
    let s: CGFloat = dirRight ? 1 : -1
    ctx.move(to: CGPoint(x: w/2 - 7*s, y: h/2 - 14))
    ctx.addLine(to: CGPoint(x: w/2 + 9*s, y: h/2))
    ctx.addLine(to: CGPoint(x: w/2 - 7*s, y: h/2 + 14))
    ctx.strokePath()
}
makeIcon("Left", w1: 40, h1: 40, w2: 80, h2: 80) { ctx, w, h in drawArrowBtn(ctx, w: w, h: h, dirRight: false) }
makeIcon("Right", w1: 40, h1: 40, w2: 80, h2: 80) { ctx, w, h in drawArrowBtn(ctx, w: w, h: h, dirRight: true) }

// 16. Restart.icns & ShutDown.icns (36x36 / 72x72) — crisp white-on-translucent royal-blue circles (sit cleanly on #94C4F3 bottom bar!)
makeIcon("Restart", w1: 36, h1: 36, w2: 72, h2: 72) { ctx, w, h in
    let rect = CGRect(x: 4, y: 4, width: w - 8, height: h - 8)
    ctx.setFillColor(rgb(58, 122, 216, 0.92))
    ctx.fillEllipse(in: rect)
    ctx.setStrokeColor(rgb(255, 255, 255, 0.92))
    ctx.setLineWidth(3)
    ctx.strokeEllipse(in: rect)

    // Circular restart arrow
    let cx = w/2, cy = h/2, r: CGFloat = 17
    ctx.setStrokeColor(rgb(255, 255, 255))
    ctx.setLineWidth(5)
    ctx.setLineCap(.round)
    ctx.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: 0.4, endAngle: .pi * 1.85, clockwise: false)
    ctx.strokePath()
    let ax = cx + r * cos(0.4), ay = cy + r * sin(0.4)
    let tri = CGMutablePath()
    tri.move(to: CGPoint(x: ax + 7, y: ay + 2))
    tri.addLine(to: CGPoint(x: ax - 6, y: ay + 7))
    tri.addLine(to: CGPoint(x: ax - 3, y: ay - 7))
    tri.closeSubpath()
    ctx.setFillColor(rgb(255, 243, 146))
    ctx.addPath(tri); ctx.fillPath()
}

makeIcon("ShutDown", w1: 36, h1: 36, w2: 72, h2: 72) { ctx, w, h in
    let rect = CGRect(x: 4, y: 4, width: w - 8, height: h - 8)
    ctx.setFillColor(rgb(58, 122, 216, 0.92))
    ctx.fillEllipse(in: rect)
    ctx.setStrokeColor(rgb(255, 255, 255, 0.92))
    ctx.setLineWidth(3)
    ctx.strokeEllipse(in: rect)

    let cx = w/2, cy = h/2, r: CGFloat = 17
    ctx.setStrokeColor(rgb(255, 255, 255))
    ctx.setLineWidth(5)
    ctx.setLineCap(.round)
    ctx.addArc(center: CGPoint(x: cx, y: cy), radius: r, startAngle: .pi * 0.72, endAngle: .pi * 2.28, clockwise: false)
    ctx.strokePath()
    ctx.setStrokeColor(rgb(255, 243, 146))
    ctx.move(to: CGPoint(x: cx, y: cy + 2))
    ctx.addLine(to: CGPoint(x: cx, y: cy + r + 3))
    ctx.strokePath()
}

// 17. BtnFocus.icns (50x50 / 100x100) — Lemon-yellow glowing ring around focused Restart/ShutDown button
makeIcon("BtnFocus", w1: 50, h1: 50, w2: 100, h2: 100) { ctx, w, h in
    let rect = CGRect(x: 9, y: 9, width: w - 18, height: h - 18)
    ctx.setFillColor(rgb(255, 243, 146, 0.30))
    ctx.fillEllipse(in: rect)
    ctx.setStrokeColor(rgb(255, 243, 146, 0.98))
    ctx.setLineWidth(6)
    ctx.strokeEllipse(in: rect)
}

// 18. Cursor.icns (24x24 / 56x80) — Cute sky-blue arrow cursor with crisp white border & soft shadow (hotspot top-left!)
func drawCursor(_ ctx: CGContext, w: CGFloat, h: CGFloat) {
    let sc = min(w / 56.0, h / 80.0)
    ctx.saveGState()
    // Flip to top-left for exact cursor geometry matching GoldenGate Cursor.png
    ctx.translateBy(x: 0, y: h)
    ctx.scaleBy(x: sc, y: -sc)

    let p = CGMutablePath()
    p.move(to: CGPoint(x: 7, y: 6))
    p.addLine(to: CGPoint(x: 7, y: 46))
    p.addLine(to: CGPoint(x: 17, y: 37))
    p.addLine(to: CGPoint(x: 24, y: 52))
    p.addLine(to: CGPoint(x: 31, y: 49))
    p.addLine(to: CGPoint(x: 24, y: 34))
    p.addLine(to: CGPoint(x: 37, y: 34))
    p.closeSubpath()

    ctx.setShadow(offset: CGSize(width: 1, height: 2), blur: 4, color: rgb(25, 58, 120, 0.40))
    ctx.addPath(p)
    ctx.setStrokeColor(rgb(255, 255, 255))
    ctx.setLineWidth(6.5)
    ctx.setLineJoin(.round)
    ctx.strokePath()

    ctx.setShadow(offset: .zero, blur: 0, color: nil)
    ctx.addPath(p)
    ctx.setFillColor(rgb(56, 124, 226))
    ctx.fillPath()
    ctx.restoreGState()
}
let cur1x = render(w: 24, h: 24) { ctx, w, h in drawCursor(ctx, w: 30, h: 42) }
let cur2x = render(w: 56, h: 80) { ctx, w, h in drawCursor(ctx, w: w, h: h) }
writeICNS(name: "Cursor", img1x: cur1x, img2x: cur2x)
previewIcons["Cursor"] = cur2x

// 19. Enter.icns (25x28 / 50x56), Dot.icns (7x7 / 14x14), Lock.icns (80x111 / 160x222), Password.icns (160x28 / 320x56)
makeIcon("Enter", w1: 25, h1: 28, w2: 50, h2: 56) { ctx, w, h in
    let rect = CGRect(x: 4, y: 7, width: 42, height: 42)
    ctx.setFillColor(rgb(255, 243, 146))
    ctx.fillEllipse(in: rect)
    ctx.setStrokeColor(rgb(54, 118, 218))
    ctx.setLineWidth(5)
    ctx.setLineCap(.round); ctx.setLineJoin(.round)
    ctx.move(to: CGPoint(x: 16, y: 28)); ctx.addLine(to: CGPoint(x: 34, y: 28))
    ctx.move(to: CGPoint(x: 26, y: 36)); ctx.addLine(to: CGPoint(x: 34, y: 28)); ctx.addLine(to: CGPoint(x: 26, y: 20))
    ctx.strokePath()
}

makeIcon("Dot", w1: 7, h1: 7, w2: 14, h2: 14) { ctx, w, h in
    ctx.setFillColor(rgb(54, 118, 218))
    ctx.fillEllipse(in: CGRect(x: 2, y: 2, width: 10, height: 10))
}

makeIcon("Lock", w1: 80, h1: 111, w2: 160, h2: 222) { ctx, w, h in
    ctx.setStrokeColor(rgb(80, 146, 238))
    ctx.setLineWidth(18)
    ctx.addArc(center: CGPoint(x: w/2, y: 136), radius: 36, startAngle: 0, endAngle: .pi, clockwise: false)
    ctx.strokePath()
    let body = CGRect(x: 24, y: 30, width: 112, height: 102)
    let bp = CGPath(roundedRect: body, cornerWidth: 24, cornerHeight: 24, transform: nil)
    ctx.addPath(bp)
    ctx.setFillColor(rgb(64, 134, 232))
    ctx.fillPath()
    ctx.setFillColor(rgb(255, 243, 146))
    ctx.fillEllipse(in: CGRect(x: w/2 - 12, y: 74, width: 24, height: 24))
}

makeIcon("Password", w1: 160, h1: 28, w2: 320, h2: 56) { ctx, w, h in
    let r = CGRect(x: 4, y: 4, width: w - 8, height: h - 8)
    let p = CGPath(roundedRect: r, cornerWidth: 16, cornerHeight: 16, transform: nil)
    ctx.addPath(p)
    ctx.setFillColor(rgb(240, 248, 255, 0.94))
    ctx.fillPath()
    ctx.addPath(p)
    ctx.setStrokeColor(rgb(255, 243, 146))
    ctx.setLineWidth(4)
    ctx.strokePath()
}

print("Packed all 29 .icns files in \(themeDir)!")

// =========================================================================
// Render Icon Contact Sheet (for visual QA)
// =========================================================================
let sheetNames = ["Apple", "HardDrive", "Windows", "AppleRecv", "AppleTM", "ResetNVRAM", "Tool", "FirmwareSettings", "Shell", "ExtHardDrive", "Selected", "Selector"]
let sheetImg = render(w: 1600, h: 640) { ctx, w, h in
    ctx.setFillColor(rgb(66, 128, 218))
    ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    for (idx, name) in sheetNames.enumerated() {
        let col = idx % 6
        let row = idx / 6
        let cx = CGFloat(col) * 260 + 150
        let cy = h - (CGFloat(row) * 300 + 160)
        if let ic = previewIcons[name] {
            let drawSz: CGFloat = min(210, CGFloat(ic.width))
            ctx.draw(ic, in: CGRect(x: cx - drawSz/2, y: cy - drawSz/2, width: drawSz, height: drawSz))
        }
        let prev = NSGraphicsContext.current
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: NSFont.boldSystemFont(ofSize: 22),
            .foregroundColor: NSColor.white
        ]
        let s = NSAttributedString(string: name, attributes: attrs)
        let sz = s.size()
        s.draw(at: NSPoint(x: cx - sz.width/2, y: cy - 135))
        NSGraphicsContext.current = prev
    }
}
savePNG(sheetImg, to: artifactSheetPath)
print("Saved icon contact sheet: \(artifactSheetPath)")

// =========================================================================
// Render Realistic 2560x1600 OpenCore OpenCanopy Boot Screen Mockup Preview!
// =========================================================================
let previewImg = render(w: 2560, h: 1600) { ctx, w, h in
    // 1. Actual Background.icns 2x image
    ctx.draw(bg2x, in: CGRect(x: 0, y: 0, width: w, height: h))

    // 2. Four realistic boot entries centered horizontally on x = 1280 (spacing 320px = 160pt @ 2x)
    // OpenCanopy vertical center: icons centered around y_tl = 735 (y_cg = 865),
    // white label at y_tl ~ 915 (y_cg = 685), Selector at y_tl ~ 995 (y_cg = 605)
    let entries: [(String, String, Bool)] = [
        ("Apple", "macOS Tahoe", true),
        ("Windows", "Windows 11", false),
        ("AppleRecv", "Recovery 26.7.5", false),
        ("ResetNVRAM", "Reset NVRAM", false)
    ]
    let slotStep: CGFloat = 320
    let startX: CGFloat = w/2 - CGFloat(entries.count - 1) * slotStep / 2.0
    let iconCenterY_cg: CGFloat = h - 735.0
    let labelY_cg: CGFloat = h - 928.0
    let selectorCenterY_cg: CGFloat = h - 1015.0

    for (iconKey, label, isSelected) in entries {
        let idx = entries.firstIndex(where: { $0.1 == label })!
        let cx = startX + CGFloat(idx) * slotStep

        // Draw Selected.icns behind active entry
        if isSelected, let sel = previewIcons["Selected"] {
            ctx.draw(sel, in: CGRect(x: cx - 144, y: iconCenterY_cg - 144, width: 288, height: 288))
        }
        // Draw OS icon (256x256)
        if let ic = previewIcons[iconKey] {
            ctx.draw(ic, in: CGRect(x: cx - 128, y: iconCenterY_cg - 128, width: 256, height: 256))
        }
        // Draw OpenCanopy dark label (automatic LightBackground rendering on light wallpaper!)
        let prev = NSGraphicsContext.current
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        let font = NSFont.systemFont(ofSize: 28, weight: isSelected ? .semibold : .medium)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: isSelected ? nsColor(34, 72, 138) : nsColor(46, 62, 88, 0.92)
        ]
        let s = NSAttributedString(string: label, attributes: attrs)
        let sz = s.size()
        s.draw(at: NSPoint(x: cx - sz.width/2, y: labelY_cg))
        NSGraphicsContext.current = prev

        // Draw Selector.icns below active entry
        if isSelected, let selArrow = previewIcons["Selector"] {
            ctx.draw(selArrow, in: CGRect(x: cx - 40, y: selectorCenterY_cg - 40, width: 80, height: 80))
        }
    }

    // 3. Bottom-center Restart & ShutDown buttons (y_tl ~ 1515 -> y_cg = 85)
    let btnY_cg: CGFloat = 78
    if let rst = previewIcons["Restart"] {
        ctx.draw(rst, in: CGRect(x: w/2 - 64 - 36, y: btnY_cg - 36, width: 72, height: 72))
    }
    if let sdn = previewIcons["ShutDown"] {
        ctx.draw(sdn, in: CGRect(x: w/2 + 64 - 36, y: btnY_cg - 36, width: 72, height: 72))
    }

    // 4. Cursor.icns hovering playfully near the selected macOS icon
    if let cur = previewIcons["Cursor"] {
        ctx.draw(cur, in: CGRect(x: startX + 76, y: iconCenterY_cg - 115, width: 56, height: 80))
    }
}
savePNG(previewImg, to: artifactPreviewPath)
savePNG(previewImg, to: "\(baseDir)/sherry_oc_preview.png")
print("Saved OpenCore boot preview: \(artifactPreviewPath)")
