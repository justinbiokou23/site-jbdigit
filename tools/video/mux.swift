// Assemble une vidéo muette et une piste WAV en MP4 (vidéo inchangée, son AAC).
// swift mux.swift video-muette.mp4 son.wav sortie.mp4
import AVFoundation

let a = CommandLine.arguments
let video = AVURLAsset(url: URL(fileURLWithPath: a[1]))
let wav = URL(fileURLWithPath: a[2])
let out = URL(fileURLWithPath: a[3])
func fail(_ m: String) -> Never { FileHandle.standardError.write((m + "\n").data(using: .utf8)!); exit(1) }

let sema = DispatchSemaphore(value: 0)

// 1. WAV -> M4A (AAC)
let m4a = URL(fileURLWithPath: NSTemporaryDirectory() + "jbdigit-\(getpid()).m4a")
try? FileManager.default.removeItem(at: m4a)
guard let toAac = AVAssetExportSession(asset: AVURLAsset(url: wav), presetName: AVAssetExportPresetAppleM4A) else { fail("export AAC") }
toAac.outputURL = m4a; toAac.outputFileType = .m4a
toAac.exportAsynchronously { sema.signal() }
sema.wait()
if toAac.status != .completed { fail("AAC : \(String(describing: toAac.error))") }

// 2. vidéo + AAC -> MP4 sans réencoder l'image
let audio = AVURLAsset(url: m4a)
let comp = AVMutableComposition()
guard let vSrc = video.tracks(withMediaType: .video).first, let aSrc = audio.tracks(withMediaType: .audio).first else { fail("pistes introuvables") }
let range = CMTimeRange(start: .zero, duration: video.duration)
let vTrack = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
try! vTrack.insertTimeRange(range, of: vSrc, at: .zero)
vTrack.preferredTransform = vSrc.preferredTransform
let aTrack = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!
try! aTrack.insertTimeRange(CMTimeRange(start: .zero, duration: CMTimeMinimum(video.duration, audio.duration)), of: aSrc, at: .zero)

try? FileManager.default.removeItem(at: out)
guard let exp = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetPassthrough) else { fail("export MP4") }
exp.outputURL = out; exp.outputFileType = .mp4; exp.shouldOptimizeForNetworkUse = true
exp.exportAsynchronously { sema.signal() }
sema.wait()
try? FileManager.default.removeItem(at: m4a)
if exp.status != .completed { fail("MP4 : \(String(describing: exp.error))") }
print("vidéo avec son : \(out.path)")
