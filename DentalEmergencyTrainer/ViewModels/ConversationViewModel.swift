import Foundation
import Combine
import AVFoundation

@MainActor
class ConversationViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var messages: [Message] = []
    @Published var isProcessing = false
    @Published var isPlaying = false
    @Published var conversationEnded = false
    @Published var evaluationResult: EvaluationResult?
    @Published var errorMessage: String?
    @Published var callDuration: TimeInterval = 0
    
    var callDurationString: String {
        let minutes = Int(callDuration) / 60
        let seconds = Int(callDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    // MARK: - Services
    private let mistralService: MistralService
    private let ttsService: MinimaxTTSService
    private let speechService: SpeechRecognitionService
    private let audioPlayer: AudioPlayerService
    
    // MARK: - Private Properties
    private let language: AppLanguage
    private var conversationHistory: [[String: String]] = []
    private var callTimer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    // End conversation detection keywords
    private let endKeywordsDE = ["kommen in die praxis", "kommen sie in die praxis", "kommen sie vorbei", "wir kommen", "ich komme"]
    private let endKeywordsEN = ["come to the practice", "come to the clinic", "we're coming", "i'm coming", "on my way"]
    
    // MARK: - Initialization
    init(language: AppLanguage) {
        self.language = language
        self.mistralService = MistralService()
        self.ttsService = MinimaxTTSService()
        self.speechService = SpeechRecognitionService(language: language)
        self.audioPlayer = AudioPlayerService()
        
        setupAudioPlayerObserver()
    }
    
    private func setupAudioPlayerObserver() {
        audioPlayer.$isPlaying
            .receive(on: DispatchQueue.main)
            .sink { [weak self] playing in
                self?.isPlaying = playing
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    func startConversation() {
        startCallTimer()
        
        // Start with the mother's first message (agent initiates)
        Task {
            await sendInitialMessage()
        }
    }
    
    func startRecording() {
        speechService.startRecording { [weak self] result in
            Task { @MainActor in
                switch result {
                case .success(let transcript):
                    if !transcript.isEmpty {
                        self?.handleUserMessage(transcript)
                    }
                case .failure(let error):
                    self?.errorMessage = self?.language.networkErrorText ?? error.localizedDescription
                }
            }
        }
    }
    
    func stopRecording() {
        speechService.stopRecording()
    }
    
    func endConversation() {
        stopCallTimer()
        Task {
            await performEvaluation()
        }
    }
    
    // MARK: - Private Methods
    private func startCallTimer() {
        callTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.callDuration += 1
            }
        }
    }
    
    private func stopCallTimer() {
        callTimer?.invalidate()
        callTimer = nil
    }
    
    private func sendInitialMessage() async {
        isProcessing = true
        
        // Send empty message to get the agent's initial greeting
        do {
            let response = try await mistralService.sendMessage(
                "",
                agentId: language.mistralAgentId,
                conversationHistory: []
            )
            
            // Add to conversation history
            conversationHistory.append(["role": "assistant", "content": response])
            
            // Add message to UI
            let message = Message(role: .assistant, content: response, timestamp: Date())
            messages.append(message)
            
            // Convert to speech
            await speakMessage(response)
            
        } catch {
            errorMessage = language.apiErrorText
        }
        
        isProcessing = false
    }
    
    private func handleUserMessage(_ text: String) {
        // Add user message to UI
        let userMessage = Message(role: .user, content: text, timestamp: Date())
        messages.append(userMessage)
        
        // Add to conversation history
        conversationHistory.append(["role": "user", "content": text])
        
        // Check for end of conversation
        if checkForConversationEnd(text) {
            Task {
                await getAgentResponse(userText: text, shouldEnd: true)
            }
        } else {
            Task {
                await getAgentResponse(userText: text, shouldEnd: false)
            }
        }
    }
    
    private func checkForConversationEnd(_ text: String) -> Bool {
        let lowercased = text.lowercased()
        let keywords = language == .german ? endKeywordsDE : endKeywordsEN
        return keywords.contains { lowercased.contains($0) }
    }
    
    private func getAgentResponse(userText: String, shouldEnd: Bool) async {
        isProcessing = true
        
        do {
            let response = try await mistralService.sendMessage(
                userText,
                agentId: language.mistralAgentId,
                conversationHistory: conversationHistory
            )
            
            // Add to conversation history
            conversationHistory.append(["role": "assistant", "content": response])
            
            // Add message to UI
            let message = Message(role: .assistant, content: response, timestamp: Date())
            messages.append(message)
            
            // Convert to speech
            await speakMessage(response)
            
            // Check if the response indicates end of conversation
            if shouldEnd || checkAgentResponseForEnd(response) {
                stopCallTimer()
                // Wait a moment before evaluation
                try? await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 seconds
                await performEvaluation()
            }
            
        } catch {
            errorMessage = language.apiErrorText
        }
        
        isProcessing = false
    }
    
    private func checkAgentResponseForEnd(_ response: String) -> Bool {
        let lowercased = response.lowercased()
        let endIndicators = ["wir kommen", "ich komme", "auf dem weg", "bis gleich", "we're coming", "i'm coming", "on our way", "see you soon"]
        return endIndicators.contains { lowercased.contains($0) }
    }
    
    private func speakMessage(_ text: String) async {
        do {
            print("🔊 TTS: Attempting to synthesize text: \(text)")
            let audioData = try await ttsService.synthesize(text: text)
            print("✅ TTS: Received audio data: \(audioData.count) bytes")
            
            await audioPlayer.play(audioData: audioData)
            print("🎵 TTS: Started audio playback")
            
            // Wait for playback to complete
            while audioPlayer.isPlaying {
                try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
            }
            print("✅ TTS: Finished audio playback")
        } catch {
            print("❌ TTS Error: \(error)")
            print("❌ TTS Error Details: \(error.localizedDescription)")
            // Continue without audio on TTS failure
        }
    }
    
    private func performEvaluation() async {
        isProcessing = true
        
        let transcript = messages.toTranscriptString()
        
        print("📋 EVALUATION: Starting evaluation")
        print("📋 TRANSCRIPT:\n\(transcript)")
        
        do {
            let evaluationResponse = try await mistralService.evaluate(
                transcript: transcript,
                agentId: "ag_019bf75cadd67108aa98e2dc23151ac7"
            )
            
            print("✅ EVALUATION RESPONSE:")
            print(evaluationResponse)
            print("---")
            
            evaluationResult = EvaluationResult.parse(from: evaluationResponse)
            
            print("📊 PARSED RESULT:")
            print("  - Mutter beruhigt: \(evaluationResult?.calmedMother ?? false)")
            print("  - Schädel-Hirn-Trauma: \(evaluationResult?.askedAboutHeadTrauma ?? false)")
            print("  - Zahn finden: \(evaluationResult?.mentionedFindTooth ?? false)")
            print("  - Lagerung erklärt: \(evaluationResult?.explainedStorage ?? false)")
            print("  - Score: \(evaluationResult?.score ?? 0)/\(evaluationResult?.maxScore ?? 4)")
            
            conversationEnded = true
            
        } catch {
            print("❌ EVALUATION ERROR: \(error)")
            print("❌ ERROR DETAILS: \(error.localizedDescription)")
            // Create a default evaluation on error
            evaluationResult = EvaluationResult(
                calmedMother: false,
                askedAboutHeadTrauma: false,
                mentionedFindTooth: false,
                explainedStorage: false,
                rawResponse: "Evaluation failed: \(error.localizedDescription)"
            )
            conversationEnded = true
        }
        
        isProcessing = false
    }
}
