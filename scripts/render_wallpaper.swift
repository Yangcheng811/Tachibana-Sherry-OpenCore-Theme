import Foundation
import AppKit
import CoreGraphics
import CoreText
import ImageIO
import UniformTypeIdentifiers

let W = 2560
let H = 1600
let outDir = "/Users/yc/.gemini/antigravity/scratch/oc-theme-sherry"

func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> CGColor {
    CGColor(srgbRed: r/255.0, green: g/255.0, blue: b/255.0, alpha: a)
}

func nsColor(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1.0) -> NSColor {
    NSColor(srgbRed: r/255.0, green: g/255.0, blue: b/255.0, alpha: a)
}

let cs = CGColorSpace(name: CGColorSpace.sRGB)!
guard let ctx = CGContext(data: nil, width: W, height: H, bitsPerComponent: 8,
                          bytesPerRow: W * 4, space: cs,
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
    fatalError("Failed to create CGContext")
}

ctx.interpolationQuality = .high
ctx.setAllowsAntialiasing(true)
ctx.setShouldAntialias(true)

// 1. Base Sky-White Fill (#EEF4FB)
ctx.setFillColor(rgb(238, 244, 251))
ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))

func tlY(_ y: CGFloat) -> CGFloat { CGFloat(H) - y }

// 2. Shooting-Star Pattern
func drawShootingStar(cx: CGFloat, cy_tl: CGFloat, radius: CGFloat) {
    let cy = tlY(cy_tl)
    ctx.saveGState()
    ctx.setStrokeColor(rgb(132, 184, 240, 0.85))
    ctx.setLineWidth(3.2)
    ctx.setLineJoin(.round)
    ctx.setLineCap(.round)

    let path = CGMutablePath()
    let innerR = radius * 0.43
    for i in 0..<10 {
        let angle = CGFloat(i) * .pi / 5.0 + .pi / 2.0
        let r = (i % 2 == 0) ? radius : innerR
        let px = cx + r * cos(angle)
        let py = cy + r * sin(angle)
        if i == 0 { path.move(to: CGPoint(x: px, y: py)) }
        else { path.addLine(to: CGPoint(x: px, y: py)) }
    }
    path.closeSubpath()
    ctx.addPath(path)
    ctx.strokePath()

    let dirX: CGFloat = cos(47.0 * .pi / 180.0)
    let dirY: CGFloat = sin(47.0 * .pi / 180.0)
    let perpX: CGFloat = -dirY
    let perpY: CGFloat = dirX

    let offsets: [(CGFloat, CGFloat, CGFloat)] = [
        (-13.0, radius * 1.05, radius * 3.15),
        (  0.0, radius * 1.15, radius * 3.55),
        ( 13.0, radius * 1.05, radius * 3.15)
    ]
    for (perpOff, startD, endD) in offsets {
        ctx.move(to: CGPoint(x: cx + dirX * startD + perpX * perpOff,
                             y: cy + dirY * startD + perpY * perpOff))
        ctx.addLine(to: CGPoint(x: cx + dirX * endD + perpX * perpOff,
                                y: cy + dirY * endD + perpY * perpOff))
        ctx.strokePath()
    }
    ctx.restoreGState()
}

let colStep: CGFloat = 246
let rowStep: CGFloat = 196
for row in -1...9 {
    let shiftX: CGFloat = (row % 2 == 0) ? 0 : colStep / 2.0
    let y_tl = CGFloat(row) * rowStep + 135.0
    for col in -1...11 {
        let x = CGFloat(col) * colStep + shiftX + 60.0
        drawShootingStar(cx: x, cy_tl: y_tl, radius: 28.0)
    }
}

// 3. Top & Bottom Castellated Battlement Borders (#94C4F3)
func drawBattlements() {
    ctx.saveGState()
    ctx.setFillColor(rgb(148, 196, 243))

    ctx.saveGState()
    ctx.translateBy(x: CGFloat(W)/2, y: CGFloat(H))
    ctx.rotate(by: -2.2 * .pi / 180.0)
    ctx.fill(CGRect(x: -1600, y: -155, width: 3200, height: 280))
    let toothW: CGFloat = 94
    let gapW: CGFloat = 62
    let toothH: CGFloat = 112
    var tx: CGFloat = -1500
    while tx < 1550 {
        ctx.fill(CGRect(x: tx, y: -155 - toothH, width: toothW, height: toothH + 4))
        tx += toothW + gapW
    }
    ctx.restoreGState()

    ctx.saveGState()
    ctx.translateBy(x: CGFloat(W)/2, y: 0)
    ctx.rotate(by: -2.2 * .pi / 180.0)
    ctx.fill(CGRect(x: -1600, y: -120, width: 3200, height: 270))
    tx = -1460
    while tx < 1550 {
        ctx.fill(CGRect(x: tx, y: 148, width: toothW, height: toothH))
        tx += toothW + gapW
    }
    ctx.restoreGState()

    ctx.restoreGState()
}
drawBattlements()

// 4. Giant Tilted Light-Blue Apple Logo Behind Sherry (#92C8FE)
func drawGiantAppleEmblem() {
    let fontCandidates = ["SF Pro Display", "Helvetica Neue", "Lucida Grande", "PingFang SC"]
    var applePath: CGPath? = nil
    for fname in fontCandidates {
        let ctFont = CTFontCreateWithName(fname as CFString, 920.0, nil)
        var unichar: UniChar = 0xF8FF
        var glyph: CGGlyph = 0
        if CTFontGetGlyphsForCharacters(ctFont, &unichar, &glyph, 1), glyph != 0 {
            if let p = CTFontCreatePathForGlyph(ctFont, glyph, nil) {
                applePath = p
                break
            }
        }
    }
    guard let path = applePath else { fatalError("No Apple glyph") }
    let bbox = path.boundingBoxOfPath

    ctx.saveGState()
    let targetH: CGFloat = 930.0
    let scale = targetH / bbox.height
    ctx.translateBy(x: 2075, y: tlY(790))
    ctx.rotate(by: -11.5 * .pi / 180.0)
    ctx.scaleBy(x: scale, y: scale)
    ctx.translateBy(x: -bbox.midX, y: -bbox.midY)

    ctx.setFillColor(rgb(146, 200, 254, 1.0))
    ctx.addPath(path)
    ctx.fillPath()
    ctx.restoreGState()
}
drawGiantAppleEmblem()

// 5. (Clean box-free airy background — zero clunky rectangle obstructing the stars & Apple logo!)

func drawInNSContext(_ block: () -> Void) {
    let prev = NSGraphicsContext.current
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
    block()
    NSGraphicsContext.current = prev
}

// 6. Top-Left Yellow Banner: "誓死效忠macOS"
func drawTopLeftBanner() {
    ctx.saveGState()
    ctx.translateBy(x: 755, y: tlY(172))
    ctx.rotate(by: 2.1 * .pi / 180.0)

    let bw: CGFloat = 1430
    let bh: CGFloat = 212
    ctx.setFillColor(rgb(255, 243, 146))
    ctx.fill(CGRect(x: -bw/2, y: -bh/2, width: bw, height: bh))

    drawInNSContext {
        let font = NSFont(name: "PingFangSC-Semibold", size: 170)
            ?? NSFont.systemFont(ofSize: 170, weight: .heavy)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: nsColor(66, 134, 228),
            .strokeColor: nsColor(66, 134, 228),
            .strokeWidth: -2.6,
            .kern: 1.5
        ]
        let str = NSAttributedString(string: "誓死效忠macOS", attributes: attrs)
        let sz = str.size()
        str.draw(at: NSPoint(x: -sz.width / 2.0, y: -sz.height / 2.0 + 7.0))
    }
    ctx.restoreGState()
}
drawTopLeftBanner()

// 7. Top-Right Diagonal Yellow Ribbon: "I use macOS, btw !"
func drawTopRightRibbon() {
    ctx.saveGState()
    ctx.translateBy(x: 2150, y: tlY(205))
    ctx.rotate(by: -29.0 * .pi / 180.0)

    let rw: CGFloat = 1420
    let rh: CGFloat = 80
    ctx.setFillColor(rgb(255, 243, 146))
    ctx.fill(CGRect(x: -rw/2, y: -rh/2, width: rw, height: rh))

    drawInNSContext {
        let font = NSFont(name: "Georgia-Bold", size: 46)
            ?? NSFont.boldSystemFont(ofSize: 46)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: nsColor(66, 134, 228)
        ]
        let text = "I use macOS, btw !    I use macOS, btw !    I use macOS, btw !"
        let str = NSAttributedString(string: text, attributes: attrs)
        let sz = str.size()
        str.draw(at: NSPoint(x: -sz.width / 2.0, y: -sz.height / 2.0 + 3.0))
    }
    ctx.restoreGState()
}
drawTopRightRibbon()

// 8. Bottom-Left Double-Layer Tilted Banner (clean margin for Restart/ShutDown at bottom-center!)
func drawBottomLeftBanner() {
    ctx.saveGState()
    ctx.translateBy(x: 725, y: tlY(1382))
    ctx.rotate(by: -2.2 * .pi / 180.0)

    let bw: CGFloat = 1360
    let bh: CGFloat = 96

    ctx.saveGState()
    ctx.rotate(by: 1.5 * .pi / 180.0)
    ctx.setFillColor(rgb(255, 243, 146))
    ctx.fill(CGRect(x: -bw/2 + 2, y: -bh/2 - 6, width: bw, height: bh))
    ctx.restoreGState()

    let frontRect = CGRect(x: -bw/2, y: -bh/2, width: bw, height: bh)
    ctx.setFillColor(rgb(232, 242, 253))
    ctx.fill(frontRect)
    ctx.setStrokeColor(rgb(138, 190, 244))
    ctx.setLineWidth(4.5)
    ctx.stroke(frontRect)

    drawInNSContext {
        let font = NSFont(name: "ArialRoundedMTBold", size: 43)
            ?? NSFont.boldSystemFont(ofSize: 43)
        let text = "Use the left and right keys to select, press Enter to confirm"
        let strokeAttrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .strokeColor: NSColor.white,
            .strokeWidth: 11.0,
            .foregroundColor: NSColor.white
        ]
        let fillAttrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: nsColor(66, 134, 228)
        ]
        let s1 = NSAttributedString(string: text, attributes: strokeAttrs)
        let s2 = NSAttributedString(string: text, attributes: fillAttrs)
        let sz = s2.size()
        let pt = NSPoint(x: -sz.width / 2.0, y: -sz.height / 2.0 + 3.0)
        s1.draw(at: pt)
        s2.draw(at: pt)
    }
    ctx.restoreGState()
}
drawBottomLeftBanner()

// 9. Composite Tachibana Sherry Cutout Flush at Bottom-Right (Zero Stretching!)
let sherryPath = "\(outDir)/sherry_cutout.png"
guard let sSrc = CGImageSourceCreateWithURL(URL(fileURLWithPath: sherryPath) as CFURL, nil),
      let sherryImg = CGImageSourceCreateImageAtIndex(sSrc, 0, nil) else {
    fatalError("Failed to load sherry_cutout.png")
}

let sScale: CGFloat = 1.38
let sW = CGFloat(sherryImg.width) * sScale
let sH = CGFloat(sherryImg.height) * sScale
let sX = CGFloat(W) - sW
let sY: CGFloat = 0

ctx.saveGState()
ctx.setShadow(offset: CGSize(width: -8, height: 6), blur: 18, color: rgb(62, 118, 200, 0.22))
ctx.draw(sherryImg, in: CGRect(x: sX, y: sY, width: sW, height: sH))
ctx.restoreGState()

guard let outImg = ctx.makeImage() else { fatalError("makeImage failed") }
let outPath = "\(outDir)/bg_sherry_macos_2560x1600.png"
guard let dest = CGImageDestinationCreateWithURL(URL(fileURLWithPath: outPath) as CFURL,
                                                 UTType.png.identifier as CFString, 1, nil) else {
    fatalError("CGImageDestination failed")
}
CGImageDestinationAddImage(dest, outImg, nil)
CGImageDestinationFinalize(dest)
print("Saved refined wallpaper: \(outPath)")
