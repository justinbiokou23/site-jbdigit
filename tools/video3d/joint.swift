import AVFoundation
// colle des morceaux de vidéo bout à bout, sans réencoder : joint sortie.mp4 a.mp4 b.mp4 …
let a = CommandLine.arguments, out = URL(fileURLWithPath: a[1]); try? FileManager.default.removeItem(at: out)
let c = AVMutableComposition(), v = c.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!; var t = CMTime.zero
for p in a.dropFirst(2) { let s = AVURLAsset(url: URL(fileURLWithPath: p)), k = s.tracks(withMediaType: .video)[0]; try! v.insertTimeRange(k.timeRange, of: k, at: t); t = t + k.timeRange.duration }
let e = AVAssetExportSession(asset: c, presetName: AVAssetExportPresetPassthrough)!; e.outputURL = out; e.outputFileType = .mp4; let g = DispatchSemaphore(value: 0); e.exportAsynchronously { g.signal() }; g.wait()
if e.status != .completed { print("ECHEC", e.error as Any); exit(1) }; print("assemblé : \(t.seconds) s")
