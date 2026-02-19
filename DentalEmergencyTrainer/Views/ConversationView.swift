import SwiftUI

struct ConversationView: View {
    let language: AppLanguage
    let onConversationEnd: ([Message], EvaluationResult) -> Void
    
    @StateObject private var viewModel: ConversationViewModel
    @State private var isRecording = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    init(language: AppLanguage, onConversationEnd: @escaping ([Message], EvaluationResult) -> Void) {
        self.language = language
        self.onConversationEnd = onConversationEnd
        _viewModel = StateObject(wrappedValue: ConversationViewModel(language: language))
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView
            
            // Chat messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.messages) { message in
                            MessageBubble(message: message, language: language)
                                .id(message.id)
                        }
                        
                        if viewModel.isProcessing {
                            ProcessingIndicator(language: language)
                                .id("processing")
                        }
                    }
                    .padding()
                }
                .onChange(of: viewModel.messages.count) { _, _ in
                    withAnimation {
                        if let lastMessage = viewModel.messages.last {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: viewModel.isProcessing) { _, isProcessing in
                    if isProcessing {
                        withAnimation {
                            proxy.scrollTo("processing", anchor: .bottom)
                        }
                    }
                }
            }
            
            // Push-to-Talk area
            pushToTalkArea
        }
        .background(Color(red: 0.95, green: 0.97, blue: 0.98))
        .onAppear {
            viewModel.startConversation()
        }
        .onChange(of: viewModel.conversationEnded) { _, ended in
            if ended, let result = viewModel.evaluationResult {
                onConversationEnd(viewModel.messages, result)
            }
        }
        .onChange(of: viewModel.errorMessage) { _, error in
            if let error = error {
                errorMessage = error
                showError = true
                viewModel.errorMessage = nil
            }
        }
        .alert(language.errorTitle, isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(language == .german ? "Besorgte Mutter" : "Worried Mother")
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 6) {
                    Circle()
                        .fill(viewModel.isPlaying ? Color.green : Color.white.opacity(0.7))
                        .frame(width: 8, height: 8)
                    Text(viewModel.isPlaying 
                         ? (language == .german ? "Spricht..." : "Speaking...")
                         : (language == .german ? "In Leitung" : "On the line"))
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            
            Spacer()
            
            // Call duration
            Text(viewModel.callDurationString)
                .font(.system(.callout, design: .monospaced))
                .foregroundColor(.white.opacity(0.9))
        }
        .padding()
        .background(
            LinearGradient(
                colors: [Color(red: 0.2, green: 0.5, blue: 0.7), Color(red: 0.15, green: 0.45, blue: 0.65)],
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }
    
    private var pushToTalkArea: some View {
        VStack(spacing: 16) {
            // Status text
            Text(statusText)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            HStack(spacing: 40) {
                // End call button
                Button(action: {
                    viewModel.endConversation()
                }) {
                    VStack(spacing: 8) {
                        Image(systemName: "phone.down.fill")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(Circle().fill(Color.red))
                            .shadow(color: .red.opacity(0.3), radius: 4, x: 0, y: 2)
                        
                        Text(language.endCallText)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .disabled(viewModel.isProcessing || viewModel.isPlaying)
                
                // Push-to-Talk button
                Button(action: {}) {
                    VStack(spacing: 8) {
                        Image(systemName: isRecording ? "mic.fill" : "mic")
                            .font(.title)
                            .foregroundColor(.white)
                            .frame(width: 80, height: 80)
                            .background(
                                Circle()
                                    .fill(
                                        isRecording
                                        ? LinearGradient(colors: [.red, .red.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                                        : LinearGradient(colors: [Color(red: 0.2, green: 0.6, blue: 0.4), Color(red: 0.15, green: 0.5, blue: 0.35)], startPoint: .top, endPoint: .bottom)
                                    )
                            )
                            .shadow(color: isRecording ? .red.opacity(0.4) : .green.opacity(0.3), radius: 8, x: 0, y: 4)
                            .scaleEffect(isRecording ? 1.1 : 1.0)
                            .animation(.spring(response: 0.3), value: isRecording)
                        
                        Text(language.holdToSpeakText)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .simultaneousGesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { _ in
                            if !isRecording && !viewModel.isProcessing && !viewModel.isPlaying {
                                isRecording = true
                                viewModel.startRecording()
                            }
                        }
                        .onEnded { _ in
                            if isRecording {
                                isRecording = false
                                viewModel.stopRecording()
                            }
                        }
                )
                .disabled(viewModel.isProcessing || viewModel.isPlaying)
            }
        }
        .padding(.vertical, 24)
        .padding(.horizontal)
        .background(
            Color.white
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: -5)
        )
    }
    
    private var statusText: String {
        if isRecording {
            return language.listeningText
        } else if viewModel.isProcessing {
            return language.processingText
        } else if viewModel.isPlaying {
            return language == .german ? "Mutter spricht..." : "Mother is speaking..."
        } else {
            return language == .german ? "Bereit" : "Ready"
        }
    }
}

struct MessageBubble: View {
    let message: Message
    let language: AppLanguage
    
    var body: some View {
        HStack {
            if message.isUser {
                Spacer(minLength: 60)
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 4) {
                Text(message.isUser 
                     ? (language == .german ? "Sie" : "You")
                     : (language == .german ? "Mutter" : "Mother"))
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text(message.content)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 18)
                            .fill(message.isUser 
                                  ? Color(red: 0.2, green: 0.5, blue: 0.7)
                                  : Color.white)
                    )
                    .foregroundColor(message.isUser ? .white : .primary)
                    .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            }
            
            if !message.isUser {
                Spacer(minLength: 60)
            }
        }
    }
}

struct ProcessingIndicator: View {
    let language: AppLanguage
    @State private var isAnimating = false
    
    var body: some View {
        HStack {
            HStack(spacing: 8) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color(red: 0.2, green: 0.5, blue: 0.7))
                        .frame(width: 8, height: 8)
                        .scaleEffect(isAnimating ? 1.0 : 0.5)
                        .animation(
                            Animation.easeInOut(duration: 0.6)
                                .repeatForever()
                                .delay(Double(index) * 0.2),
                            value: isAnimating
                        )
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white)
            )
            .shadow(color: .black.opacity(0.05), radius: 2, x: 0, y: 1)
            
            Spacer()
        }
        .onAppear {
            isAnimating = true
        }
    }
}

#Preview {
    ConversationView(language: .german, onConversationEnd: { _, _ in })
}
