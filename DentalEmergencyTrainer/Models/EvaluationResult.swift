import Foundation

struct EvaluationResult: Identifiable {
    let id = UUID()
    let calmedMother: Bool
    let askedAboutHeadTrauma: Bool
    let mentionedFindTooth: Bool
    let explainedStorage: Bool
    let rawResponse: String
    
    var score: Int {
        var count = 0
        if calmedMother { count += 1 }
        if askedAboutHeadTrauma { count += 1 }
        if mentionedFindTooth { count += 1 }
        if explainedStorage { count += 1 }
        return count
    }
    
    var maxScore: Int { 4 }
    
    var scorePercentage: Double {
        Double(score) / Double(maxScore)
    }
    
    var gradeColor: String {
        switch score {
        case 4:
            return "green"
        case 3:
            return "yellow"
        case 2:
            return "orange"
        default:
            return "red"
        }
    }
    
    static func parse(from response: String) -> EvaluationResult {
        let lowercased = response.lowercased()
        
        print("🔍 PARSING EVALUATION RESPONSE")
        print("🔍 Response length: \(response.count) characters")
        
        // Parse each criterion - looking for positive indicators in structured format
        // Criterion 1: Mutter beruhigen / Calmed mother
        let calmed = parseCriterion(
            response: lowercased,
            keywords: ["mutter beruhig", "beruhig", "calm"],
            criterionNumber: "1",
            criterionName: "Mutter beruhigen"
        )
        
        // Criterion 2: Schädel-Hirn-Trauma / Head trauma
        let headTrauma = parseCriterion(
            response: lowercased,
            keywords: ["schädel-hirn-trauma", "schädel", "kopf", "trauma", "head trauma", "head injury"],
            criterionNumber: "2",
            criterionName: "Schädel-Hirn-Trauma"
        )
        
        // Criterion 3: Zahn auffinden / Find tooth
        let findTooth = parseCriterion(
            response: lowercased,
            keywords: ["zahn auffinden", "zahn such", "zahn find", "find.*tooth", "search.*tooth"],
            criterionNumber: "3",
            criterionName: "Zahn auffinden"
        )
        
        // Criterion 4: Lagerung / Storage
        let storage = parseCriterion(
            response: lowercased,
            keywords: ["lagerung", "milch", "storage", "milk", "lagern"],
            criterionNumber: "4",
            criterionName: "Lagerung"
        )
        
        return EvaluationResult(
            calmedMother: calmed,
            askedAboutHeadTrauma: headTrauma,
            mentionedFindTooth: findTooth,
            explainedStorage: storage,
            rawResponse: response
        )
    }
    
    private static func parseCriterion(response: String, keywords: [String], criterionNumber: String, criterionName: String) -> Bool {
        // Look for the criterion number pattern followed by JA/YES
        let criterionPattern = "\(criterionNumber).*?:"
        
        if let range = response.range(of: criterionPattern, options: .regularExpression) {
            let startIndex = range.upperBound
            let endIndex = response.index(startIndex, offsetBy: min(100, response.distance(from: startIndex, to: response.endIndex)))
            let criterionText = String(response[startIndex..<endIndex])
            
            print("  📌 \(criterionName): Found pattern '\(criterionNumber).' - Context: '\(criterionText.prefix(50))...'")
            
            // Check for positive indicators within reasonable distance
            let hasJa = criterionText.contains("ja") && !criterionText.contains("nein")
            let hasYes = criterionText.contains("yes") && !criterionText.contains("no")
            let hasCheckmark = criterionText.contains("✓") || criterionText.contains("✅")
            
            let result = hasJa || hasYes || hasCheckmark
            print("  \(result ? "✅" : "❌") \(criterionName): \(result ? "JA" : "NEIN") (ja:\(hasJa), yes:\(hasYes), checkmark:\(hasCheckmark))")
            
            return result
        }
        
        // Fallback: check if any keyword appears with JA/YES nearby
        print("  ⚠️ \(criterionName): No number pattern found, checking keywords...")
        for keyword in keywords {
            if let keywordRange = response.range(of: keyword, options: .regularExpression) {
                let searchStart = response.index(keywordRange.lowerBound, offsetBy: -20, limitedBy: response.startIndex) ?? response.startIndex
                let searchEnd = response.index(keywordRange.upperBound, offsetBy: 50, limitedBy: response.endIndex) ?? response.endIndex
                let contextText = String(response[searchStart..<searchEnd])
                
                if (contextText.contains("ja") || contextText.contains("yes") || contextText.contains("✓")) &&
                   !(contextText.contains("nein") || contextText.contains("no")) {
                    print("  ✅ \(criterionName): Found via keyword '\(keyword)'")
                    return true
                }
            }
        }
        
        print("  ❌ \(criterionName): Not found")
        return false
    }
}

struct EvaluationCriterion: Identifiable {
    let id = UUID()
    let titleDE: String
    let titleEN: String
    let fulfilled: Bool
    
    func title(for language: AppLanguage) -> String {
        switch language {
        case .german:
            return titleDE
        case .english:
            return titleEN
        }
    }
}

extension EvaluationResult {
    var criteria: [EvaluationCriterion] {
        [
            EvaluationCriterion(
                titleDE: "Mutter beruhigen",
                titleEN: "Calm the mother",
                fulfilled: calmedMother
            ),
            EvaluationCriterion(
                titleDE: "Nach Anzeichen von Schädel-Hirn-Trauma fragen",
                titleEN: "Ask about signs of head trauma",
                fulfilled: askedAboutHeadTrauma
            ),
            EvaluationCriterion(
                titleDE: "Ausgeschlagenen Zahn auffinden lassen",
                titleEN: "Have them find the knocked-out tooth",
                fulfilled: mentionedFindTooth
            ),
            EvaluationCriterion(
                titleDE: "Über Lagerung des ausgeschlagenen Zahnes aufklären (Milch)",
                titleEN: "Explain storage of the knocked-out tooth (milk)",
                fulfilled: explainedStorage
            )
        ]
    }
}
