import SwiftUI

struct EvaluationView: View {
    let result: EvaluationResult
    let transcript: [Message]
    let language: AppLanguage
    let onRestart: () -> Void
    
    @State private var showTranscript = false
    @State private var animateScore = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: scoreIcon)
                        .font(.system(size: 60))
                        .foregroundStyle(scoreGradient)
                        .shadow(color: scoreColor.opacity(0.3), radius: 10, x: 0, y: 5)
                    
                    Text(language.evaluationTitle)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.4))
                }
                .padding(.top, 40)
                
                // Score circle
                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 12)
                        .frame(width: 160, height: 160)
                    
                    Circle()
                        .trim(from: 0, to: animateScore ? result.scorePercentage : 0)
                        .stroke(scoreGradient, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .frame(width: 160, height: 160)
                        .rotationEffect(.degrees(-90))
                        .animation(.easeOut(duration: 1.0), value: animateScore)
                    
                    VStack(spacing: 4) {
                        Text("\(result.score)")
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(scoreColor)
                        Text("/ \(result.maxScore)")
                            .font(.title3)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.vertical, 20)
                
                // Criteria list
                VStack(spacing: 12) {
                    ForEach(result.criteria) { criterion in
                        CriterionRow(criterion: criterion, language: language)
                    }
                }
                .padding(.horizontal)
                
                // Debug: Raw AI Response (for development)
                if !result.rawResponse.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("🤖 AI Response (Debug)")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)
                        
                        Text(result.rawResponse)
                            .font(.caption)
                            .foregroundColor(.primary)
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.gray.opacity(0.1))
                            )
                    }
                    .padding(.horizontal)
                }
                
                // Transcript toggle
                VStack(spacing: 16) {
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            showTranscript.toggle()
                        }
                    }) {
                        HStack {
                            Image(systemName: "doc.text")
                            Text(language.transcriptTitle)
                            Spacer()
                            Image(systemName: showTranscript ? "chevron.up" : "chevron.down")
                        }
                        .font(.headline)
                        .foregroundColor(Color(red: 0.2, green: 0.5, blue: 0.7))
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white)
                                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
                        )
                    }
                    
                    if showTranscript {
                        TranscriptView(messages: transcript, language: language)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(.horizontal)
                
                // Restart button
                Button(action: onRestart) {
                    HStack {
                        Image(systemName: "arrow.clockwise")
                        Text(language.newSimulationText)
                    }
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.2, green: 0.6, blue: 0.4), Color(red: 0.15, green: 0.5, blue: 0.35)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                    )
                    .shadow(color: .green.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                animateScore = true
            }
        }
    }
    
    private var scoreIcon: String {
        switch result.score {
        case 4:
            return "star.circle.fill"
        case 3:
            return "checkmark.circle.fill"
        case 2:
            return "exclamationmark.circle.fill"
        default:
            return "xmark.circle.fill"
        }
    }
    
    private var scoreColor: Color {
        switch result.score {
        case 4:
            return Color(red: 0.2, green: 0.7, blue: 0.3)
        case 3:
            return Color(red: 0.8, green: 0.7, blue: 0.2)
        case 2:
            return Color(red: 0.9, green: 0.5, blue: 0.2)
        default:
            return Color(red: 0.8, green: 0.2, blue: 0.2)
        }
    }
    
    private var scoreGradient: LinearGradient {
        LinearGradient(
            colors: [scoreColor, scoreColor.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct CriterionRow: View {
    let criterion: EvaluationCriterion
    let language: AppLanguage
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: criterion.fulfilled ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.title2)
                .foregroundColor(criterion.fulfilled ? Color(red: 0.2, green: 0.7, blue: 0.3) : Color(red: 0.8, green: 0.3, blue: 0.3))
            
            Text(criterion.title(for: language))
                .font(.body)
                .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.4))
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

struct TranscriptView: View {
    let messages: [Message]
    let language: AppLanguage
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(messages.filter { $0.role != .system }) { message in
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.isUser 
                         ? (language == .german ? "Zahnarzt" : "Dentist")
                         : (language == .german ? "Mutter" : "Mother"))
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(message.isUser ? Color(red: 0.2, green: 0.5, blue: 0.7) : Color(red: 0.6, green: 0.4, blue: 0.5))
                    
                    Text(message.content)
                        .font(.body)
                        .foregroundColor(.primary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                if message.id != messages.filter({ $0.role != .system }).last?.id {
                    Divider()
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
    }
}

#Preview {
    EvaluationView(
        result: EvaluationResult(
            calmedMother: true,
            askedAboutHeadTrauma: false,
            mentionedFindTooth: true,
            explainedStorage: true,
            rawResponse: "Test"
        ),
        transcript: [
            Message(role: .assistant, content: "Hallo, mein Sohn ist gestürzt!", timestamp: Date()),
            Message(role: .user, content: "Beruhigen Sie sich, ich helfe Ihnen.", timestamp: Date())
        ],
        language: .german,
        onRestart: {}
    )
}
