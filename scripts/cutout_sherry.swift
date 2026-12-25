import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let srcPath = "/Users/yc/.gemini/antigravity/scratch/oc-theme-sherry/src/Tachibana_Sherry_Fedora/background.jpg"
let outDir = "/Users/yc/.gemini/antigravity/scratch/oc-theme-sherry"

guard let src = CGImageSourceCreateWithURL(URL(fileURLWithPath: srcPath) as CFURL, nil),
      let fullImg = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
    fatalError("Failed to load background.jpg")
}

let cropRect = CGRect(x: 1470, y: 270, width: 450, height: 810)
guard let cropped = fullImg.cropping(to: cropRect) else { fatalError("Crop failed") }

let w = cropped.width
let h = cropped.height
let bytesPerRow = w * 4
var rgba = [UInt8](repeating: 0, count: w * h * 4)

let cs = CGColorSpaceCreateDeviceRGB()
guard let ctx = CGContext(data: &rgba, width: w, height: h, bitsPerComponent: 8,
                          bytesPerRow: bytesPerRow, space: cs,
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
    fatalError("Context failed")
}
ctx.draw(cropped, in: CGRect(x: 0, y: 0, width: w, height: h))

func savePNG(_ img: CGImage, to path: String) {
    let url = URL(fileURLWithPath: path) as CFURL
    guard let dest = CGImageDestinationCreateWithURL(url, UTType.png.identifier as CFString, 1, nil) else {
        fatalError("Dest failed")
    }
    CGImageDestinationAddImage(dest, img, nil)
    CGImageDestinationFinalize(dest)
}

@inline(__always)
func isBgColor(_ r: Int, _ g: Int, _ b: Int, x: Int, y: Int) -> Bool {
    // Top-right yellow ribbon & its text (entire triangle above diagonal line)
    if Double(y) < 0.58 * Double(x - 265) + 12.0 {
        return true
    }

    // Protect Sherry's white hat bunny + white hat bow + white ribbons (x in 275..405, y in 25..185)
    let inHatWhiteZone = (x >= 275 && x <= 405 && y >= 25 && y <= 185)

    // 1. Sky white / Fedora white
    if inHatWhiteZone {
        // Sky is cool #EEF4FB (b-r >= 11, r <= 242); white bunny/bow is neutral (b-r <= 10)
        if r >= 224 && r <= 243 && g >= 234 && g <= 249 && b >= 245 && (b - r) >= 11 && (b - r) <= 26 {
            return true
        }
    } else {
        if r >= 224 && g >= 232 && b >= 240 && (b - r) <= 26 && (b - r) >= -4 && (g - r) >= -4 {
            return true
        }
    }

    // 2. Fedora / Battlement / Star-stroke sky blue
    if b >= 210 && g >= 165 && r >= 110 && b >= g && g >= r {
        let t = Double(250 - r) / 108.0
        let expG = 247.0 - t * 52.0
        let expB = 253.0 - t * 6.0
        if abs(Double(g) - expG) <= 24.0 && abs(Double(b) - expB) <= 24.0 {
            if inHatWhiteZone && (b - r) < 12 { return false }
            return true
        }
    }

    return false
}

// BFS flood fill from borders
var isBg = [Bool](repeating: false, count: w * h)
var queue = [Int]()
queue.reserveCapacity(w * h / 2)

func trySeed(_ x: Int, _ y: Int) {
    let idx = y * w + x
    if isBg[idx] { return }
    let o = idx * 4
    if isBgColor(Int(rgba[o]), Int(rgba[o+1]), Int(rgba[o+2]), x: x, y: y) {
        isBg[idx] = true
        queue.append(idx)
    }
}

for x in 0..<w {
    trySeed(x, 0)
    trySeed(x, h - 1)
}
for y in 0..<h {
    trySeed(0, y)
    trySeed(w - 1, y)
}

var head = 0
let dx = [1, -1, 0, 0]
let dy = [0, 0, 1, -1]
while head < queue.count {
    let cur = queue[head]
    head += 1
    let cx = cur % w
    let cy = cur / w
    for d in 0..<4 {
        let nx = cx + dx[d]
        let ny = cy + dy[d]
        if nx >= 0 && nx < w && ny >= 0 && ny < h {
            let nidx = ny * w + nx
            if !isBg[nidx] {
                let o = nidx * 4
                if isBgColor(Int(rgba[o]), Int(rgba[o+1]), Int(rgba[o+2]), x: nx, y: ny) {
                    isBg[nidx] = true
                    queue.append(nidx)
                }
            }
        }
    }
}

// Trim thin protruding light-blue star-tail whiskers near bottom skirt (y > 560)
for _ in 0..<18 {
    var toClear = [Int]()
    for y in 560..<(h - 1) {
        for x in 1..<(w - 1) {
            let idx = y * w + x
            if isBg[idx] { continue }
            var bgN = 0
            for ny in (y-1)...(y+1) {
                for nx in (x-1)...(x+1) {
                    if isBg[ny * w + nx] { bgN += 1 }
                }
            }
            if bgN >= 5 {
                let o = idx * 4
                let r = Int(rgba[o]), g = Int(rgba[o+1]), b = Int(rgba[o+2])
                if b >= 180 && g >= 160 && r >= 120 && b >= g && (b - r) >= 8 {
                    toClear.append(idx)
                }
            }
        }
    }
    if toClear.isEmpty { break }
    for idx in toClear { isBg[idx] = true }
}

// Keep ONLY the largest connected foreground component
var compId = [Int](repeating: -1, count: w * h)
var bestComp = -1
var bestSize = 0
var nextComp = 0
var cQueue = [Int]()
cQueue.reserveCapacity(w * h / 2)

for i in 0..<(w * h) {
    if isBg[i] || compId[i] != -1 { continue }
    let cid = nextComp
    nextComp += 1
    compId[i] = cid
    cQueue.removeAll(keepingCapacity: true)
    cQueue.append(i)
    var qh = 0
    while qh < cQueue.count {
        let cur = cQueue[qh]
        qh += 1
        let cx = cur % w
        let cy = cur / w
        for d in 0..<4 {
            let nx = cx + dx[d]
            let ny = cy + dy[d]
            if nx >= 0 && nx < w && ny >= 0 && ny < h {
                let nidx = ny * w + nx
                if !isBg[nidx] && compId[nidx] == -1 {
                    compId[nidx] = cid
                    cQueue.append(nidx)
                }
            }
        }
    }
    if cQueue.count > bestSize {
        bestSize = cQueue.count
        bestComp = cid
    }
}

for i in 0..<(w * h) {
    if !isBg[i] && compId[i] != bestComp {
        isBg[i] = true
    }
}

// Gentle 1-px edge anti-aliasing
var outRgba = rgba
for y in 0..<h {
    for x in 0..<w {
        let idx = y * w + x
        if isBg[idx] {
            outRgba[idx*4] = 0; outRgba[idx*4+1] = 0; outRgba[idx*4+2] = 0; outRgba[idx*4+3] = 0
            continue
        }
        if x > 0 && x < w - 1 && y > 0 && y < h - 1 {
            var bgN = 0
            for ny in (y-1)...(y+1) {
                for nx in (x-1)...(x+1) {
                    if isBg[ny * w + nx] { bgN += 1 }
                }
            }
            if bgN >= 2 {
                let o = idx * 4
                let r = Int(rgba[o]), g = Int(rgba[o+1]), b = Int(rgba[o+2])
                if b > 175 && g > 155 && (b - r) > 16 {
                    let a = max(56, 255 - bgN * 30)
                    outRgba[o] = UInt8(r * a / 255)
                    outRgba[o+1] = UInt8(g * a / 255)
                    outRgba[o+2] = UInt8(b * a / 255)
                    outRgba[o+3] = UInt8(a)
                }
            }
        }
    }
}

let cutCtx = CGContext(data: &outRgba, width: w, height: h, bitsPerComponent: 8,
                       bytesPerRow: bytesPerRow, space: cs,
                       bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
let cutImg = cutCtx.makeImage()!
savePNG(cutImg, to: "\(outDir)/sherry_cutout.png")

let diagW = w * 3
var diagBuf = [UInt8](repeating: 255, count: diagW * h * 4)
let diagCtx = CGContext(data: &diagBuf, width: diagW, height: h, bitsPerComponent: 8,
                        bytesPerRow: diagW * 4, space: cs,
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
diagCtx.draw(cropped, in: CGRect(x: 0, y: 0, width: w, height: h))
diagCtx.setFillColor(red: 1.0, green: 0.15, blue: 0.65, alpha: 1.0)
diagCtx.fill(CGRect(x: w, y: 0, width: w, height: h))
diagCtx.draw(cutImg, in: CGRect(x: w, y: 0, width: w, height: h))
diagCtx.setFillColor(red: 0.10, green: 0.14, blue: 0.24, alpha: 1.0)
diagCtx.fill(CGRect(x: w * 2, y: 0, width: w, height: h))
diagCtx.draw(cutImg, in: CGRect(x: w * 2, y: 0, width: w, height: h))

savePNG(diagCtx.makeImage()!, to: "\(outDir)/sherry_cutout_check.png")
print("Done! Final Sherry foreground: \(bestSize) px")
