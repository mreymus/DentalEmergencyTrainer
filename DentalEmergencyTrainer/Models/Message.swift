import Foundation

struct Message: Identifiable, Equatable {
    let id = UUID()
    let role: MessageRole
    let content: String
    let timestamp: Date
    
    enum MessageRole: String {
        case user = "user"
        case assistant = "assistant"
        case system = "system"
    }
    
    var isUser: Bool {
        role == .user
    }
    
    var displayRole: String {
        switch role {
        case .user:
            return "Zahnarzt"
        case .assistant:
            return "Mutter"
        case .system:
            return "System"
        }
    }
}

extension Array where Element == Message {
    func toTranscriptString() -> String {
        self.filter { $0.role != .system }
            .map { "\($0.displayRole): \($0.content)" }
            .joined(separator: "\n\n")
    }
}
