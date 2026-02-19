import SwiftUI

struct ContentView: View {
    @State private var selectedLanguage: AppLanguage?
    @State private var showConversation = false
    @State private var conversationEnded = false
    @State private var evaluationResult: EvaluationResult?
    @State private var transcript: [Message] = []
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Medical professional background gradient
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.95, green: 0.97, blue: 0.98),
                        Color(red: 0.90, green: 0.94, blue: 0.96)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                if let result = evaluationResult, conversationEnded {
                    EvaluationView(
                        result: result,
                        transcript: transcript,
                        language: selectedLanguage ?? .german,
                        onRestart: {
                            resetSimulation()
                        }
                    )
                } else if showConversation, let language = selectedLanguage {
                    ConversationView(
                        language: language,
                        onConversationEnd: { messages, result in
                            self.transcript = messages
                            self.evaluationResult = result
                            self.conversationEnded = true
                        }
                    )
                } else {
                    LanguageSelectionView(
                        onLanguageSelected: { language in
                            selectedLanguage = language
                            showConversation = true
                        }
                    )
                }
            }
        }
    }
    
    private func resetSimulation() {
        selectedLanguage = nil
        showConversation = false
        conversationEnded = false
        evaluationResult = nil
        transcript = []
    }
}

#Preview {
    ContentView()
}
