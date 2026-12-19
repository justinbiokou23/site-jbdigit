// Rend une page HTML animée en vidéo MP4 (H.264) image par image avec WebKit.
// swift render.swift page.html sortie.mp4 durée fps [--frame t]   (--frame : exporte une seule image PNG à l'instant t)
import Cocoa
import WebKit
import AVFoundation

let a = CommandLine.arguments
let page = URL(fileURLWithPath: a[1]), out = URL(fileURLWithPath: a[2])
let duration = Double(a[3])!, fps = Int32(a[4])!
var stills: [Double] = []
if let i = a.firstIndex(of: "--frame") { stills = a[(i + 1)...].compactMap { Double($0) } }
let W = 1080, H = 1920

func fail(_ m: String) -> Never { FileHandle.standardError.write((m + "\n").data(using: .utf8)!); exit(1) }

final class Renderer: NSObject, WKNavigationDelegate {
  let web: WKWebView, scale: CGFloat
  var writer: AVAssetWriter!, input: AVAssetWriterInput!, adaptor: AVAssetWriterInputPixelBufferAdaptor!
  var frame = 0, total = 0
  init(_ web: WKWebView, scale: CGFloat) { self.web = web; self.scale = scale }

  func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
    // polices, images et iframes du site
    DispatchQueue.main.asyncAfter(deadline: .now() + 6) { stills.isEmpty ? self.startVideo() : self.shootStill(0) }
  }

  func snapshot(at t: Double, attempt: Int = 1, _ done: @escaping (CGImage) -> Void) {
    web.evaluateJavaScript("seek(\(t))") { _, err in
      if let err = err { fail("seek: \(err)") }
      let cfg = WKSnapshotConfiguration()
      cfg.rect = CGRect(x: 0, y: 0, width: W, height: H)
      cfg.snapshotWidth = NSNumber(value: Double(W) / Double(self.scale))
      cfg.afterScreenUpdates = true
      self.web.takeSnapshot(with: cfg) { img, err in
        guard let img = img, let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
          // échec ponctuel de WebKit : on réessaie quelques fois avant d'abandonner
          if attempt < 5 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.snapshot(at: t, attempt: attempt + 1, done) }
            return
          }
          fail("capture: \(String(describing: err))")
        }
        done(cg)
      }
    }
  }

  func shootStill(_ k: Int) {
    if k >= stills.count { exit(0) }
    snapshot(at: stills[k]) { cg in
      let rep = NSBitmapImageRep(cgImage: cg)
      let path = out.deletingPathExtension().path + String(format: "-%05.2f.png", stills[k])
      try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
      print("image : \(path)")
      self.shootStill(k + 1)
    }
  }

  func startVideo() {
    try? FileManager.default.removeItem(at: out)
    writer = try! AVAssetWriter(outputURL: out, fileType: .mp4)
    input = AVAssetWriterInput(mediaType: .video, outputSettings: [
      AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: W, AVVideoHeightKey: H,
      AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: 10_000_000, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel],
    ])
    input.expectsMediaDataInRealTime = false
    adaptor = AVAssetWriterInputPixelBufferAdaptor(assetWriterInput: input, sourcePixelBufferAttributes: [
      kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32ARGB, kCVPixelBufferWidthKey as String: W, kCVPixelBufferHeightKey as String: H,
    ])
    writer.add(input)
    writer.startWriting(); writer.startSession(atSourceTime: .zero)
    total = Int(duration * Double(fps))
    step()
  }

  func step() {
    if frame >= total {
      input.markAsFinished()
      writer.finishWriting { print("vidéo : \(out.path)"); exit(self.writer.status == .completed ? 0 : 1) }
      return
    }
    snapshot(at: Double(frame) / Double(fps)) { cg in
      while !self.input.isReadyForMoreMediaData { RunLoop.current.run(until: Date().addingTimeInterval(0.01)) }
      var pb: CVPixelBuffer?
      CVPixelBufferPoolCreatePixelBuffer(nil, self.adaptor.pixelBufferPool!, &pb)
      guard let buf = pb else { fail("pixel buffer") }
      CVPixelBufferLockBaseAddress(buf, [])
      let ctx = CGContext(data: CVPixelBufferGetBaseAddress(buf), width: W, height: H, bitsPerComponent: 8,
                          bytesPerRow: CVPixelBufferGetBytesPerRow(buf), space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGImageAlphaInfo.noneSkipFirst.rawValue)!
      ctx.draw(cg, in: CGRect(x: 0, y: 0, width: W, height: H))
      CVPixelBufferUnlockBaseAddress(buf, [])
      self.adaptor.append(buf, withPresentationTime: CMTime(value: CMTimeValue(self.frame), timescale: fps))
      self.frame += 1
      if self.frame % 60 == 0 { print("\(self.frame)/\(self.total)") }
      self.step()
    }
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: W, height: H), styleMask: [.borderless], backing: .buffered, defer: false)
let web = WKWebView(frame: NSRect(x: 0, y: 0, width: W, height: H))
window.contentView = web
let renderer = Renderer(web, scale: window.backingScaleFactor)
web.navigationDelegate = renderer
web.loadFileURL(page, allowingReadAccessTo: URL(fileURLWithPath: "/"))
app.run()
