import Foundation

enum MinimaxError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case networkError(Error)
    case decodingError(Error)
    case apiError(String)
    case audioDataMissing
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .apiError(let message):
            return "API error: \(message)"
        case .audioDataMissing:
            return "Audio data missing in response"
        }
    }
}

class MinimaxTTSService {
    private let baseURL = "https://api.minimaxi.chat/v1/t2a_v2"
    private let apiKey = "INSERT_YOUR_MINIMAX_API_KEY"
    private let voiceId = "INSERT_YOUR_MINIMAX_VOICE_ID"  // Create a custom voice in Minimax console
    private let model = "speech-02-turbo"
    
    struct TTSRequest: Encodable {
        let model: String
        let text: String
        let voice_setting: VoiceSetting
        
        struct VoiceSetting: Encodable {
            let voice_id: String
        }
    }
    
    struct TTSResponse: Decodable {
        let data: AudioData?
        let base_resp: BaseResponse?
        let extra_info: ExtraInfo?
        
        struct AudioData: Decodable {
            let audio: String // Base64 encoded audio - NOT optional
        }
        
        struct BaseResponse: Decodable {
            let status_code: Int?
            let status_msg: String?
        }
        
        struct ExtraInfo: Decodable {
            let audio_length: Double?
            let audio_sample_rate: Int?
            let audio_size: Int?
        }
    }
    
    func synthesize(text: String) async throws -> Data {
        // Clean the text before sending to TTS
        let cleanedText = cleanTextForTTS(text)
        print("🎤 Minimax TTS: Starting synthesis for text: \(text)")
        print("🧹 Minimax TTS: Cleaned text for TTS: \(cleanedText)")
        
        guard let url = URL(string: baseURL) else {
            print("❌ Minimax TTS: Invalid URL")
            throw MinimaxError.invalidURL
        }
        
        let requestBody = TTSRequest(
            model: model,
            text: cleanedText,
            voice_setting: TTSRequest.VoiceSetting(voice_id: voiceId)
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)
        request.timeoutInterval = 30
        
        print("📡 Minimax TTS: Sending request to \(baseURL)")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Minimax TTS: Invalid response type")
                throw MinimaxError.invalidResponse
            }
            
            print("📥 Minimax TTS: Received response with status code: \(httpResponse.statusCode)")
            
            if httpResponse.statusCode != 200 {
                let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
                print("❌ Minimax TTS: API Error: \(errorBody)")
                throw MinimaxError.apiError("Status \(httpResponse.statusCode): \(errorBody)")
            }
            
            // Log the raw response for debugging (truncated)
            if let responseString = String(data: data, encoding: .utf8) {
                let truncated = responseString.count > 500 
                    ? String(responseString.prefix(500)) + "... (truncated, total \(responseString.count) chars)"
                    : responseString
                print("📄 Minimax TTS: Raw response: \(truncated)")
            }
            
            let ttsResponse = try JSONDecoder().decode(TTSResponse.self, from: data)
            
            // Check for API-level errors
            if let baseResp = ttsResponse.base_resp,
               let statusCode = baseResp.status_code,
               statusCode != 0 {
                let message = baseResp.status_msg ?? "Unknown API error"
                print("❌ Minimax TTS: API status error: \(message)")
                throw MinimaxError.apiError(message)
            }
            
            // Extract audio data
            guard let audioData = ttsResponse.data else {
                print("❌ Minimax TTS: No data field in response")
                throw MinimaxError.audioDataMissing
            }
            
            let audioString = audioData.audio
            print("🔍 Minimax TTS: Audio string length: \(audioString.count) characters")
            print("🔍 Minimax TTS: Audio string prefix (first 50 chars): \(String(audioString.prefix(50)))")
            
            // Try multiple decoding methods - HEX FIRST (most likely for this API)
            var decodedAudio: Data?
            
            // 1. Hex decoding (try this FIRST based on the header we see)
            if let hexData = Data(hexString: audioString) {
                decodedAudio = hexData
                print("✅ Minimax TTS: Decoded audio using Hex")
                
                // Log the actual header
                if hexData.count > 10 {
                    let header = hexData.prefix(10).map { String(format: "%02X", $0) }.joined()
                    print("🔍 Minimax TTS: Decoded audio header: \(header)")
                }
            }
            // 2. Base64 decoding (fallback)
            else if let base64Data = Data(base64Encoded: audioString) {
                decodedAudio = base64Data
                print("✅ Minimax TTS: Decoded audio using Base64")
                
                if base64Data.count > 10 {
                    let header = base64Data.prefix(10).map { String(format: "%02X", $0) }.joined()
                    print("🔍 Minimax TTS: Decoded audio header: \(header)")
                }
            }
            // 3. UTF8 fallback
            else if let utf8Data = audioString.data(using: .utf8) {
                decodedAudio = utf8Data
                print("✅ Minimax TTS: Decoded audio using UTF8")
            }
            
            guard let finalAudioData = decodedAudio else {
                print("❌ Minimax TTS: Failed to decode audio with any method")
                print("❌ Minimax TTS: Audio string prefix: \(String(audioString.prefix(100)))")
                throw MinimaxError.audioDataMissing
            }
            
            print("✅ Minimax TTS: Successfully decoded audio data: \(finalAudioData.count) bytes")
            
            return finalAudioData
            
        } catch let error as MinimaxError {
            throw error
        } catch let error as DecodingError {
            print("❌ Minimax TTS: Decoding error: \(error)")
            throw MinimaxError.decodingError(error)
        } catch {
            print("❌ Minimax TTS: Network error: \(error)")
            throw MinimaxError.networkError(error)
        }
    }
    
    // MARK: - Text Cleaning
    private func cleanTextForTTS(_ text: String) -> String {
        var cleaned = text
        
        // Remove text between asterisks (e.g., *zitternd*, *voll*)
        cleaned = cleaned.replacingOccurrences(
            of: "\\*[^*]*\\*",
            with: "",
            options: .regularExpression
        )
        
        // Remove text in square brackets (e.g., [keuchend], [schluchzend])
        cleaned = cleaned.replacingOccurrences(
            of: "\\[[^\\]]*\\]",
            with: "",
            options: .regularExpression
        )
        
        // Remove quotation marks that might confuse the API
        cleaned = cleaned.replacingOccurrences(of: "\"", with: "")
        
        // Replace em-dashes and special dashes with regular dashes
        cleaned = cleaned.replacingOccurrences(of: "—", with: "-")
        cleaned = cleaned.replacingOccurrences(of: "–", with: "-")
        
        // Remove multiple consecutive dashes
        cleaned = cleaned.replacingOccurrences(
            of: "-+",
            with: " ",
            options: .regularExpression
        )
        
        // Clean up multiple spaces
        cleaned = cleaned.replacingOccurrences(
            of: "\\s+",
            with: " ",
            options: .regularExpression
        )
        
        // Trim whitespace
        cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // If text is too long, truncate it (Minimax might have a limit)
        if cleaned.count > 500 {
            cleaned = String(cleaned.prefix(500))
        }
        
        return cleaned
    }
}

// MARK: - Data Extension for Hex Decoding
extension Data {
    init?(hexString: String) {
        let cleanString = hexString.replacingOccurrences(of: " ", with: "")
        guard cleanString.count % 2 == 0 else { return nil }
        
        var data = Data()
        var index = cleanString.startIndex
        
        while index < cleanString.endIndex {
            let nextIndex = cleanString.index(index, offsetBy: 2)
            let hexByte = String(cleanString[index..<nextIndex])
            
            guard let byte = UInt8(hexByte, radix: 16) else { return nil }
            data.append(byte)
            index = nextIndex
        }
        
        self = data
    }
}

