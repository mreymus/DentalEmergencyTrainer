# 🦷 Dental Emergency Trainer

[![Platform](https://img.shields.io/badge/Platform-iOS%2017%2B-blue?logo=apple)](https://developer.apple.com/ios/)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange?logo=swift)](https://swift.org)
[![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-blue)](https://developer.apple.com/xcode/swiftui/)
[![AI](https://img.shields.io/badge/AI-Mistral%20Agents-blueviolet)](https://mistral.ai)
[![TTS](https://img.shields.io/badge/TTS-Minimax-green)](https://minimaxi.com)
[![License](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

> **AI-powered iOS simulation app** for training dental professionals to handle emergency phone calls — with automatic performance evaluation in German and English.

---

## Overview

Dental Emergency Trainer simulates realistic patient emergency calls so dentists and dental staff can practice triage decisions, communication skills, and clinical reasoning under pressure. The patient is portrayed by a Mistral AI agent; the trainee responds via push-to-talk speech. After the call ends, a second AI agent automatically scores the performance across four clinical criteria.

The app is bilingual (**Deutsch / English**) and designed exclusively for iPhone in portrait orientation.

---

## Features

- **Push-to-Talk Interface** — realistic phone call simulation with a single hold-button
- **AI Patient Agent** — Mistral agent portrays a stressed patient with a realistic dental emergency scenario
- **Automatic Evaluation** — second Mistral agent scores the conversation on four criteria (history-taking, triage, communication, action steps)
- **Text-to-Speech** — natural-sounding patient voice via Minimax TTS
- **On-Device Speech Recognition** — transcribes the trainee's speech using iOS `SFSpeechRecognizer`
- **Full Transcript** — complete conversation log shown after each session
- **Bilingual** — full German and English support, independently configurable agents per language
- **Clean SwiftUI Design** — medical-professional aesthetic, portrait-only

---

## Architecture

```
DentalEmergencyTrainer/
├── DentalEmergencyTrainerApp.swift     # App entry point
├── ContentView.swift                    # Root navigation / state machine
│
├── Models/
│   ├── AppLanguage.swift               # Language enum + all UI strings + agent IDs
│   ├── Message.swift                   # Conversation message model
│   └── EvaluationResult.swift          # Structured evaluation / scoring model
│
├── Services/
│   ├── MistralService.swift            # Mistral Agents API client
│   ├── MinimaxTTSService.swift         # Minimax Text-to-Speech client
│   ├── AudioPlayerService.swift        # AVFoundation audio playback
│   └── SpeechRecognitionService.swift  # iOS on-device speech recognition
│
├── ViewModels/
│   └── ConversationViewModel.swift     # Conversation state & orchestration
│
└── Views/
    ├── LanguageSelectionView.swift     # Start screen — language picker
    ├── ConversationView.swift          # Active call UI
    └── EvaluationView.swift            # Post-call results & transcript
```

---

## Requirements

| Requirement | Version |
|---|---|
| Xcode | 15.0+ |
| iOS Deployment Target | 17.0+ |
| Mistral API | Account + Agent IDs required |
| Minimax API | Account + API Key + Voice ID required |

---

## Setup

### 1. Clone the repository

```bash
git clone https://github.com/mreymus/DentalEmergencyTrainer.git
cd DentalEmergencyTrainer
open DentalEmergencyTrainer.xcodeproj
```

### 2. Configure API keys

> ⚠️ **Security notice — read before entering any keys**
>
> This repository is a **local test build** intended for personal evaluation with your own API credentials. The source files contain clearly labelled placeholders (`INSERT_YOUR_…`) rather than real keys, so no secrets are committed.
>
> **Do not commit real API keys to source control.** Before sharing a fork or deploying the app in any form, move all credentials out of the source files and into a secure storage mechanism:
> - **iOS Keychain** (`SecItemAdd` / `SecItemCopyMatching`) — the platform-native, encrypted credential store; recommended for production
> - **Environment variables / `.xcconfig` file** — inject keys at build time and add the config file to `.gitignore`
> - **Remote configuration service** — fetch credentials at runtime from a secured backend (e.g., Firebase Remote Config, your own authenticated endpoint)
>
> Never push a `.swift` file containing a real API key to a public or private repository.

Open `DentalEmergencyTrainer/Services/MistralService.swift` and replace the placeholder with your Mistral API key:

```swift
private let apiKey = "INSERT_YOUR_MISTRAL_API_KEY"
```

Open `DentalEmergencyTrainer/Services/MinimaxTTSService.swift` and replace the placeholders:

```swift
private let apiKey = "INSERT_YOUR_MINIMAX_API_KEY"
private let voiceId = "INSERT_YOUR_MINIMAX_VOICE_ID"
```

### 3. Configure Mistral Agent IDs

Open `DentalEmergencyTrainer/Models/AppLanguage.swift` and replace the agent IDs for each language:

```swift
var mistralAgentId: String {
    switch self {
    case .german:  return "YOUR_GERMAN_AGENT_ID"
    case .english: return "YOUR_ENGLISH_AGENT_ID"
    }
}
```

Create your agents at [console.mistral.ai](https://console.mistral.ai). The agents should be prompted to portray a distressed patient calling a dental practice with an emergency.

> **Note:** A separate agent handles evaluation. Its ID is configured in `ConversationViewModel.swift`.

### 4. Build & Run

Select your device or simulator in Xcode and press **⌘ R**. Speech recognition requires a physical device (microphone access).

---

## How It Works

```
User selects language
        ↓
Incoming call animation
        ↓
User answers → Push-to-talk conversation with AI patient
        ↓
User ends call
        ↓
Transcript sent to evaluation agent (Mistral)
        ↓
Structured score returned (4 criteria, 0–100 each)
        ↓
Results & full transcript displayed
```

---

## Evaluation Criteria

The evaluation agent scores each session on:

1. **Anamnese / History-Taking** — Did the trainee gather relevant patient information?
2. **Triage** — Was the urgency correctly assessed?
3. **Kommunikation / Communication** — Was the trainee clear, calm, and professional?
4. **Maßnahmen / Action Steps** — Were appropriate next steps recommended?

Full details: [`DentalEmergencyTrainer/EVALUATION_SYSTEM.md`](DentalEmergencyTrainer/EVALUATION_SYSTEM.md)

---

## Contributing

Contributions are welcome — whether new emergency scenarios, language support, UI improvements, or unit tests.

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) for community standards.

```bash
# Fork the repo, create a feature branch
git checkout -b feature/your-feature-name
# Make your changes, then open a Pull Request
```

---

## License

This project is licensed under the **MIT License** — see [LICENSE](LICENSE) for details.

---

## Acknowledgements

- [Mistral AI](https://mistral.ai) — LLM agents for patient simulation and evaluation
- [Minimax](https://minimaxi.com) — Text-to-Speech for realistic patient voice
- Built with [SwiftUI](https://developer.apple.com/xcode/swiftui/) and Apple's [Speech Framework](https://developer.apple.com/documentation/speech)
