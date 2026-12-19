// Capture une page HTML en PNG avec WebKit : swift snapshot.swift page.html sortie.png largeur hauteur
import Cocoa
import WebKit

let args = CommandLine.arguments
let page = URL(fileURLWithPath: args[1])
let out = URL(fileURLWithPath: args[2])
let w = CGFloat(Double(args[3]) ?? 1640), h = CGFloat(Double(args[4]) ?? 924)

final class Shooter: NSObject, WKNavigationDelegate {
  let web: WKWebView
  init(_ web: WKWebView) { self.web = web }
  func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
    // laisse le temps aux polices, aux iframes et aux animations d'entrée
    DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
      let cfg = WKSnapshotConfiguration()
      cfg.rect = CGRect(x: 0, y: 0, width: w, height: h)
      cfg.snapshotWidth = NSNumber(value: Double(w))
      cfg.afterScreenUpdates = true
      webView.takeSnapshot(with: cfg) { img, err in
        guard let img = img, let tiff = img.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff),
              let png = rep.representation(using: .png, properties: [:]) else {
          FileHandle.standardError.write("capture impossible: \(String(describing: err))\n".data(using: .utf8)!); exit(1)
        }
        try! png.write(to: out)
        exit(0)
      }
    }
  }
}

let app = NSApplication.shared
app.setActivationPolicy(.prohibited)
let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: w, height: h), styleMask: [.borderless], backing: .buffered, defer: false)
let web = WKWebView(frame: NSRect(x: 0, y: 0, width: w, height: h))
window.contentView = web
let shooter = Shooter(web)
web.navigationDelegate = shooter
web.loadFileURL(page, allowingReadAccessTo: page.deletingLastPathComponent())
DispatchQueue.main.asyncAfter(deadline: .now() + 60) { FileHandle.standardError.write("délai dépassé\n".data(using: .utf8)!); exit(2) }
app.run()
