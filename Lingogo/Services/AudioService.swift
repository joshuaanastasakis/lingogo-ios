//
//  AudioService.swift
//  Lingogo
//

import Foundation
import AVFoundation

class AudioService: NSObject, ObservableObject {
    static let shared = AudioService()

    @Published var isPlaying = false
    @Published var isRecording = false

    private var audioPlayer: AVAudioPlayer?
    private var audioRecorder: AVAudioRecorder?
    private var recordingURL: URL?

    private let synthesizer = AVSpeechSynthesizer()

    override init() {
        super.init()
        setupAudioSession()
    }

    private func setupAudioSession() {
        #if os(iOS)
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to setup audio session: \(error)")
        }
        #endif
    }

    // MARK: - Text-to-Speech

    func speak(text: String, language: String) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: languageCodeToLocale(language))
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.9
        utterance.pitchMultiplier = 1.0

        synthesizer.stopSpeaking(at: .immediate)
        synthesizer.speak(utterance)
        isPlaying = true
    }

    func stopSpeaking() {
        synthesizer.stopSpeaking(at: .immediate)
        isPlaying = false
    }

    // MARK: - Audio Playback

    func playAudio(base64: String) {
        guard let data = Data(base64Encoded: base64) else { return }

        do {
            audioPlayer = try AVAudioPlayer(data: data)
            audioPlayer?.delegate = self
            audioPlayer?.play()
            isPlaying = true
        } catch {
            print("Failed to play audio: \(error)")
        }
    }

    func playAudio(url: URL) {
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            audioPlayer?.play()
            isPlaying = true
        } catch {
            print("Failed to play audio: \(error)")
        }
    }

    func stopPlaying() {
        audioPlayer?.stop()
        isPlaying = false
    }

    // MARK: - Recording

    func startRecording() throws -> URL {
        #if os(iOS)
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioFilename = documentsPath.appendingPathComponent("recording_\(Date().timeIntervalSince1970).m4a")

        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
        audioRecorder?.record()
        recordingURL = audioFilename
        isRecording = true

        return audioFilename
        #else
        throw NSError(domain: "AudioService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Recording not supported on macOS"])
        #endif
    }

    func stopRecording() -> URL? {
        audioRecorder?.stop()
        isRecording = false
        return recordingURL
    }

    // MARK: - Speech-to-Text

    func transcribe(audioURL: URL, language: String) async throws -> String {
        let data = try Data(contentsOf: audioURL)
        let base64 = data.base64EncodedString()

        struct STTRequest: Encodable {
            let audio: String
            let language: String
        }

        struct STTResponse: Decodable {
            let text: String
        }

        let response: STTResponse = try await APIClient.shared.post(
            "/stt",
            body: STTRequest(audio: base64, language: language)
        )

        return response.text
    }

    // MARK: - Helpers

    private func languageCodeToLocale(_ code: String) -> String {
        switch code {
        case "el": return "el-GR"
        case "es": return "es-ES"
        case "de": return "de-DE"
        case "fr": return "fr-FR"
        case "it": return "it-IT"
        case "pt": return "pt-PT"
        case "ja": return "ja-JP"
        default: return "en-US"
        }
    }
}

extension AudioService: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async {
            self.isPlaying = false
        }
    }
}
