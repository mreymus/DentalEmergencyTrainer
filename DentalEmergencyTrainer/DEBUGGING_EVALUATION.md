# Debugging der Evaluation - Anleitung

## Problem
Die Evaluation scheint nicht korrekt zu funktionieren. Die App zeigt möglicherweise falsche oder keine Ergebnisse an.

## Debugging-Tools aktiviert

Ich habe umfangreiches Logging hinzugefügt, um das Problem zu identifizieren:

### 1. Console-Logging

Öffnen Sie die **Xcode Console** (⇧⌘C) während Sie die App testen.

#### Was Sie sehen werden:

**Beim Start der Evaluation:**
```
📋 EVALUATION: Starting evaluation
📋 TRANSCRIPT:
Zahnarzt: [Ihre Nachricht]
Mutter: [Agent Nachricht]
...
```

**Bei API-Aufruf:**
```
🤖 MISTRAL EVALUATE: Starting evaluation
🤖 Agent ID: ag_019bf75cadd67108aa98e2dc23151ac7
🤖 PROMPT LENGTH: [Anzahl] characters
🤖 Sending request to Mistral API...
🤖 HTTP Status: 200
✅ MISTRAL RESPONSE RECEIVED ([Anzahl] characters)
```

**Bei erfolgreichem Response:**
```
✅ EVALUATION RESPONSE:
[Vollständige Antwort des Agenten]
---
```

**Beim Parsing:**
```
🔍 PARSING EVALUATION RESPONSE
🔍 Response length: [Anzahl] characters
  📌 Mutter beruhigen: Found pattern '1.' - Context: '...'
  ✅ Mutter beruhigen: JA (ja:true, yes:false, checkmark:false)
  📌 Schädel-Hirn-Trauma: Found pattern '2.' - Context: '...'
  ❌ Schädel-Hirn-Trauma: NEIN (ja:false, yes:false, checkmark:false)
  ...
```

**Finale Ergebnisse:**
```
📊 PARSED RESULT:
  - Mutter beruhigt: true
  - Schädel-Hirn-Trauma: false
  - Zahn finden: true
  - Lagerung erklärt: false
  - Score: 2/4
```

**Bei Fehlern:**
```
❌ EVALUATION ERROR: [Fehler]
❌ ERROR DETAILS: [Details]
```

### 2. UI-Debug-Anzeige

In der **EvaluationView** wird jetzt auch die rohe AI-Antwort angezeigt:

```
🤖 AI Response (Debug)
[Vollständige Antwort des Mistral-Agenten]
```

Dies erscheint zwischen den Kriterien und dem Transkript.

## Häufige Probleme und Lösungen

### Problem 1: Agent antwortet nicht im erwarteten Format

**Symptom:** Alle Kriterien werden als "NEIN" gewertet, obwohl sie erfüllt wurden.

**Diagnose in Console:**
```
🔍 PARSING EVALUATION RESPONSE
  ⚠️ Mutter beruhigen: No number pattern found, checking keywords...
  ❌ Mutter beruhigen: Not found
```

**Lösung:** Der Agent antwortet nicht im erwarteten Format. Überprüfen Sie die rohe Antwort in der UI oder Console.

**Erwartetes Format:**
```
1. Mutter beruhigen: JA
   [Begründung]

2. Nach Schädel-Hirn-Trauma fragen: NEIN
   [Begründung]

3. Zahn auffinden lassen: JA
   [Begründung]

4. Lagerung aufklären (Milch): JA
   [Begründung]
```

**Alternative Formate die funktionieren sollten:**
- `1. Mutter beruhigen: Ja` (Klein geschrieben)
- `1. Mutter beruhigen ✓` (Mit Checkmark)
- `Mutter beruhigen: JA` (Ohne Nummer, aber mit Keyword)

### Problem 2: API-Fehler

**Symptom:** Fehler in Console:
```
❌ API Error Response: Status 401: Unauthorized
```

**Lösung:** API-Key ist ungültig oder abgelaufen. Überprüfen Sie den `apiKey` in `MistralService.swift`.

**Symptom:** Fehler in Console:
```
❌ API Error Response: Status 404: Agent not found
```

**Lösung:** Die Agent-ID `ag_019bf75cadd67108aa98e2dc23151ac7` existiert nicht oder ist falsch. Überprüfen Sie die Agent-ID in der Mistral-Console.

### Problem 3: Timeout

**Symptom:** Fehler nach 30 Sekunden:
```
❌ NetworkError: The request timed out
```

**Lösung:** 
1. Überprüfen Sie die Internetverbindung
2. Der Evaluations-Prompt könnte zu lang sein
3. Erhöhen Sie den Timeout in `MistralService.swift`:
   ```swift
   request.timeoutInterval = 60 // Von 30 auf 60 Sekunden
   ```

### Problem 4: Parsing funktioniert nicht richtig

**Symptom:** Agent gibt korrekte Antwort, aber Parsing erkennt "NEIN" statt "JA".

**Diagnose:**
Überprüfen Sie die Console-Ausgabe beim Parsing:
```
  📌 Mutter beruhigen: Found pattern '1.' - Context: 'nein, die mutter wurde...'
  ❌ Mutter beruhigen: NEIN (ja:false, yes:false, checkmark:false)
```

**Problem:** Das Wort "NEIN" wird vor "JA" gefunden, und die Logik schließt "JA" aus wenn "NEIN" vorhanden ist.

**Lösung:** Verbessern Sie die Parsing-Logik in `EvaluationResult.swift`:
```swift
// Prüfe ob JA VOR NEIN kommt
let jaPosition = criterionText.range(of: "ja")
let neinPosition = criterionText.range(of: "nein")

if let ja = jaPosition, let nein = neinPosition {
    hasJa = ja.lowerBound < nein.lowerBound
} else {
    hasJa = jaPosition != nil
}
```

## Wie man die Evaluation testet

### Test 1: Perfektes Gespräch (4/4 Punkte erwartet)

**Testskript:**
1. Starten Sie die Simulation
2. Wenn die Mutter panisch ist, sagen Sie: "Beruhigen Sie sich, wir helfen Ihnen"
3. Fragen Sie: "Ist Ihr Sohn bei Bewusstsein? Hat er Übelkeit oder Erbrechen?"
4. Sagen Sie: "Suchen Sie bitte den ausgeschlagenen Zahn"
5. Erklären Sie: "Legen Sie den Zahn in ein Glas Milch, fassen Sie ihn nicht an der Wurzel an"

**Erwartetes Ergebnis:** 4/4 Punkte

### Test 2: Unvollständiges Gespräch (2/4 Punkte erwartet)

**Testskript:**
1. Starten Sie die Simulation
2. Sagen Sie: "Beruhigen Sie sich"
3. Sagen Sie: "Suchen Sie den Zahn"
4. Beenden Sie ohne nach Trauma zu fragen oder Lagerung zu erklären

**Erwartetes Ergebnis:** 2/4 Punkte

### Test 3: Minimales Gespräch (0/4 Punkte erwartet)

**Testskript:**
1. Starten Sie die Simulation
2. Sagen Sie nur: "Kommen Sie in die Praxis"
3. Beenden Sie

**Erwartetes Ergebnis:** 0/4 Punkte

## Agent-ID Überprüfung

Der Evaluations-Agent hat die ID: `ag_019bf75cadd67108aa98e2dc23151ac7`

**So überprüfen Sie, ob der Agent existiert:**

1. Gehen Sie zur Mistral AI Console: https://console.mistral.ai/
2. Navigieren Sie zu "Agents"
3. Suchen Sie nach dem Agent mit dieser ID
4. Überprüfen Sie, ob der Agent aktiviert ist

**Agent-Konfiguration sollte enthalten:**
- **Name**: Dental Emergency Evaluator (oder ähnlich)
- **Model**: mistral-large oder mistral-medium
- **Instructions**: Sollte die Evaluationskriterien enthalten

**Wichtig**: Ersetzen Sie diese Agent-ID durch Ihre eigene Agent-ID, die Sie in der Mistral Console erstellt haben.

## Weitere Hilfe

Wenn das Problem weiterhin besteht:

1. **Kopieren Sie die Console-Ausgabe** komplett
2. **Kopieren Sie die rohe AI-Antwort** aus der UI
3. **Beschreiben Sie das erwartete vs. tatsächliche Verhalten**

Mit diesen Informationen kann das Problem genauer diagnostiziert werden.

## Debug-Code später entfernen

⚠️ **WICHTIG:** Die Debug-Ausgaben sollten vor dem Production-Release entfernt werden:

1. Entfernen Sie alle `print()` Statements in:
   - `ConversationViewModel.swift` → `performEvaluation()`
   - `MistralService.swift` → `evaluate()`
   - `EvaluationResult.swift` → `parse()` und `parseCriterion()`

2. Entfernen Sie die Debug-Anzeige in:
   - `EvaluationView.swift` → "🤖 AI Response (Debug)" Sektion

Oder kommentieren Sie sie mit einem Feature-Flag aus:
```swift
#if DEBUG
    print("Debug info")
#endif
```
