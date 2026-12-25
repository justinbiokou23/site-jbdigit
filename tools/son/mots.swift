import Foundation
import Speech
import AVFoundation
// Transcription locale par macOS, avec l'instant de chaque mot.   mots a.wav b.wav …  →  fichier \t texte \t mot@début mot@début …
@main struct M { static func main() async throws {
  for f in CommandLine.arguments.dropFirst() {
    let t = SpeechTranscriber(locale: Locale(identifier: "fr-FR"), transcriptionOptions: [], reportingOptions: [], attributeOptions: [.audioTimeRange]); let a = SpeechAnalyzer(modules: [t])
    let r = Task { var s = "", m = [String](); for try await x in t.results { s += String(x.text.characters); for u in x.text.runs { let w = String(x.text[u.range].characters).trimmingCharacters(in: .whitespaces); if let q = u.audioTimeRange, !w.isEmpty { m.append(w.replacingOccurrences(of: " ", with: "_") + "@" + String(format: "%.2f", q.start.seconds)) } } }; return s + "\t" + m.joined(separator: " ") }
    let u = try AVAudioFile(forReading: URL(fileURLWithPath: f)); if let e = try await a.analyzeSequence(from: u) { try await a.finalizeAndFinish(through: e) } else { await a.cancelAndFinishNow() }
    print(f + "\t" + (try await r.value)) } } }
