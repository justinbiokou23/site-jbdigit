import AVFoundation
// Voix naturelles du Mac (Siri / neurales), inaccessibles à « say ».
// usage : swift tts.swift taches.tsv   (une ligne : identifiant \t débit 0-1 \t hauteur \t texte \t sortie.caf)
// À lancer avec « swift » (interprété) : un binaire compilé ne voit pas ces voix.
let lines = try! String(contentsOfFile: CommandLine.arguments[1], encoding: .utf8).split(separator: "\n")
let voices = AVSpeechSynthesisVoice.speechVoices()
let synth = AVSpeechSynthesizer()
for line in lines {
  let f = line.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
  guard f.count == 5, let voice = voices.first(where: { $0.identifier == f[0] }) else { print("ERREUR", line); continue }
  let u = AVSpeechUtterance(string: f[3]); u.voice = voice; u.rate = Float(f[1])!; u.pitchMultiplier = Float(f[2])!
  var file: AVAudioFile?; var done = false; var frames: AVAudioFrameCount = 0
  synth.write(u) { buf in
    guard let pcm = buf as? AVAudioPCMBuffer else { return }
    if pcm.frameLength == 0 { done = true; return }
    if file == nil { file = try! AVAudioFile(forWriting: URL(fileURLWithPath: f[4]), settings: pcm.format.settings, commonFormat: pcm.format.commonFormat, interleaved: pcm.format.isInterleaved) }
    try! file!.write(from: pcm); frames += pcm.frameLength
  }
  let deadline = Date().addingTimeInterval(60)
  while !done && Date() < deadline { RunLoop.main.run(until: Date().addingTimeInterval(0.02)) }
  print("ok", f[4], String(format: "%.2fs", Double(frames) / (file?.processingFormat.sampleRate ?? 1)))
}
