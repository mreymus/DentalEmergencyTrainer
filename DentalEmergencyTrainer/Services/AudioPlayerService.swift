import Foundation
import AVFoundation
import Combine

class AudioPlayerService: NSObject, ObservableObject {
    @Published var isPlaying = false
    
    private var audioPlayer: AVAudioPlayer?
    private var continuation: CheckedContinuation<Void, Never>?
    
    override init() {
        super.init()
        configureAudioSession()
    }
    
    private func configureAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(.playback, mode: .default, options: [.duckOthers])
            try audioSession.setActive(true)
        } catch {
            print("Failed to configure audio session: \(error)")
        }
    }
    
    func play(audioData: Data) async {
        print("🔊 AudioPlayer: Starting playback with \(audioData.count) bytes of audio data")
        
        await withCheckedContinuation { continuation in
            self.continuation = continuation
            
            DispatchQueue.main.async { [weak self] in
                guard let self = self else {
                    print("❌ AudioPlayer: Self is nil")
                    continuation.resume()
                    return
                }
                
                do {
                    // Ensure audio session is configured for playback
                    let audioSession = AVAudioSession.sharedInstance()
                    try audioSession.setCategory(.playback, mode: .default, options: [.duckOthers])
                    try audioSession.setActive(true)
                    print("✅ AudioPlayer: Audio session configured")
                    
                    // Always use file-based playback
                    // Determine file extension based on data header
                    let fileExtension: String
                    if audioData.count > 4 {
                        let header = audioData.prefix(4)
                        let headerBytes = [UInt8](header)
                        
                        print("🔍 AudioPlayer: Audio header bytes: \(headerBytes.map { String(format: "%02X", $0) }.joined())")
                        
                        // Check for RIFF (WAV) - 0x52494646
                        if headerBytes[0] == 0x52 && headerBytes[1] == 0x49 && headerBytes[2] == 0x46 && headerBytes[3] == 0x46 {
                            fileExtension = "wav"
                            print("✅ AudioPlayer: Detected WAV format")
                        }
                        // Check for ID3 tag (MP3 with ID3) - 0x494433
                        else if headerBytes[0] == 0x49 && headerBytes[1] == 0x44 && headerBytes[2] == 0x33 {
                            fileExtension = "mp3"
                            print("✅ AudioPlayer: Detected MP3 with ID3 tag")
                        }
                        // Check for MP3 sync word - 0xFFxFB or 0xFFxFA
                        else if headerBytes[0] == 0xFF && (headerBytes[1] & 0xE0) == 0xE0 {
                            fileExtension = "mp3"
                            print("✅ AudioPlayer: Detected MP3 sync")
                        }
                        else {
                            fileExtension = "wav" // Default to WAV now
                            print("⚠️ AudioPlayer: Unknown format, defaulting to WAV")
                        }
                    } else {
                        fileExtension = "wav"
                        print("⚠️ AudioPlayer: Data too short, defaulting to WAV")
                    }
                    
                    let tempURL = FileManager.default.temporaryDirectory
                        .appendingPathComponent(UUID().uuidString)
                        .appendingPathExtension(fileExtension)
                    
                    print("🎵 AudioPlayer: Using file extension: \(fileExtension)")
                    
                    try audioData.write(to: tempURL)
                    print("📁 AudioPlayer: Wrote audio to temp file: \(tempURL)")
                    
                    self.audioPlayer = try AVAudioPlayer(contentsOf: tempURL)
                    self.audioPlayer?.delegate = self
                    self.audioPlayer?.prepareToPlay()
                    
                    print("🎵 AudioPlayer: Audio duration: \(self.audioPlayer?.duration ?? 0) seconds")
                    
                    let success = self.audioPlayer?.play() ?? false
                    if success {
                        self.isPlaying = true
                        print("✅ AudioPlayer: Playback started successfully")
                    } else {
                        print("❌ AudioPlayer: Failed to start playback")
                        self.isPlaying = false
                        continuation.resume()
                        self.continuation = nil
                        // Clean up temp file
                        try? FileManager.default.removeItem(at: tempURL)
                    }
                    
                    // Clean up temp file after a delay (when playback finishes)
                    DispatchQueue.global().asyncAfter(deadline: .now() + (self.audioPlayer?.duration ?? 0) + 1) {
                        try? FileManager.default.removeItem(at: tempURL)
                        print("🗑️ AudioPlayer: Cleaned up temp file")
                    }
                } catch {
                    print("❌ AudioPlayer: Failed to play audio: \(error)")
                    print("❌ AudioPlayer: Error details: \(error.localizedDescription)")
                    self.isPlaying = false
                    continuation.resume()
                    self.continuation = nil
                }
            }
        }
    }
    
    func stop() {
        audioPlayer?.stop()
        audioPlayer = nil
        isPlaying = false
        continuation?.resume()
        continuation = nil
    }
}

extension AudioPlayerService: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async { [weak self] in
            self?.isPlaying = false
            self?.audioPlayer = nil
            self?.continuation?.resume()
            self?.continuation = nil
        }
    }
    
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        DispatchQueue.main.async { [weak self] in
            print("Audio decode error: \(error?.localizedDescription ?? "unknown")")
            self?.isPlaying = false
            self?.audioPlayer = nil
            self?.continuation?.resume()
            self?.continuation = nil
        }
    }
}
