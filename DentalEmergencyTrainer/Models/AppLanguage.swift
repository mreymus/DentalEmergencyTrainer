import Foundation

enum AppLanguage: String, CaseIterable {
    case german = "de"
    case english = "en"
    
    var displayName: String {
        switch self {
        case .german:
            return "Deutsch"
        case .english:
            return "English"
        }
    }
    
    var flagEmoji: String {
        switch self {
        case .german:
            return "🇩🇪"
        case .english:
            return "🇬🇧"
        }
    }
    
    var mistralAgentId: String {
        switch self {
        case .german:
            return "ag_019bf5babaf576d5889c1e44d6e77600"
        case .english:
            return "ag_019bf74f6a15737d8111a7962b47a5b8"
        }
    }
    
    var speechRecognitionLocale: String {
        switch self {
        case .german:
            return "de-DE"
        case .english:
            return "en-US"
        }
    }
    
    // UI Strings
    var startSimulationTitle: String {
        switch self {
        case .german:
            return "Simulation starten"
        case .english:
            return "Start Simulation"
        }
    }
    
    var incomingCallText: String {
        switch self {
        case .german:
            return "Eingehender Anruf..."
        case .english:
            return "Incoming call..."
        }
    }
    
    var answerCallText: String {
        switch self {
        case .german:
            return "Anruf annehmen"
        case .english:
            return "Answer Call"
        }
    }
    
    var holdToSpeakText: String {
        switch self {
        case .german:
            return "Gedrückt halten zum Sprechen"
        case .english:
            return "Hold to speak"
        }
    }
    
    var listeningText: String {
        switch self {
        case .german:
            return "Ich höre zu..."
        case .english:
            return "Listening..."
        }
    }
    
    var processingText: String {
        switch self {
        case .german:
            return "Verarbeite..."
        case .english:
            return "Processing..."
        }
    }
    
    var endCallText: String {
        switch self {
        case .german:
            return "Auflegen"
        case .english:
            return "End Call"
        }
    }
    
    var evaluationTitle: String {
        switch self {
        case .german:
            return "Auswertung"
        case .english:
            return "Evaluation"
        }
    }
    
    var transcriptTitle: String {
        switch self {
        case .german:
            return "Gesprächsprotokoll"
        case .english:
            return "Transcript"
        }
    }
    
    var newSimulationText: String {
        switch self {
        case .german:
            return "Neue Simulation"
        case .english:
            return "New Simulation"
        }
    }
    
    var errorTitle: String {
        switch self {
        case .german:
            return "Fehler"
        case .english:
            return "Error"
        }
    }
    
    var networkErrorText: String {
        switch self {
        case .german:
            return "Netzwerkfehler. Bitte überprüfen Sie Ihre Internetverbindung."
        case .english:
            return "Network error. Please check your internet connection."
        }
    }
    
    var apiErrorText: String {
        switch self {
        case .german:
            return "API-Fehler. Bitte versuchen Sie es später erneut."
        case .english:
            return "API error. Please try again later."
        }
    }
}
