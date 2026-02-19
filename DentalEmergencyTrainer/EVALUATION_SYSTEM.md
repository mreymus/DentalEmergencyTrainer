# Evaluations-System für Dental Emergency Trainer

## Übersicht

Die App verwendet einen Mistral AI-Agenten zur automatischen Bewertung von simulierten Notfall-Gesprächen zwischen einem Zahnarzt und einer besorgten Mutter.

## Evaluationskriterien

Der Evaluations-Agent bewertet das Gespräch anhand von **4 Hauptkriterien**:

### 1. Mutter beruhigen
- **Ziel**: Der Nutzer soll einfühlsam und beruhigend auf die besorgte Mutter eingehen
- **Bewertung**: JA/NEIN

### 2. Nach Anzeichen von Schädel-Hirn-Trauma fragen
- **Ziel**: Der Nutzer soll nach möglichen Symptomen eines Schädel-Hirn-Traumas fragen
- **Wichtige Fragen**: 
  - Bewusstseinsverlust?
  - Übelkeit/Erbrechen?
  - Schwindel?
  - Kopfschmerzen?
- **Bewertung**: JA/NEIN

### 3. Ausgeschlagenen Zahn auffinden lassen
- **Ziel**: Der Nutzer soll die Mutter auffordern, den ausgeschlagenen Zahn zu suchen
- **Wichtig**: Zahn muss gefunden werden, um ihn replantieren zu können
- **Bewertung**: JA/NEIN

### 4. Über Lagerung des ausgeschlagenen Zahnes aufklären (Milch)
- **Ziel**: Der Nutzer soll erklären, wie der Zahn bis zur Replantation gelagert werden soll
- **Optimale Lagerung**: In Milch oder spezieller Zahnrettungsbox
- **Wichtig**: Nicht in Wasser, nicht trocken lagern, nicht an der Wurzel berühren
- **Bewertung**: JA/NEIN

## Technische Implementation

### Workflow

1. **Gesprächsende**: Nach Beendigung des Simulationsgesprächs wird automatisch die Evaluation ausgelöst
2. **Transkript-Erstellung**: Alle Nachrichten werden in ein strukturiertes Transkript umgewandelt
3. **API-Call**: Das Transkript wird an den Mistral Evaluations-Agenten gesendet
4. **Parsing**: Die Antwort wird geparst und in ein strukturiertes `EvaluationResult` umgewandelt
5. **Darstellung**: Die Ergebnisse werden visuell mit Checkmarks/X-Marks angezeigt

### Code-Dateien

#### `MistralService.swift`
```swift
func evaluate(transcript: String, agentId: String) async throws -> String
```
- Sendet das Transkript an den Mistral Evaluations-Agenten
- Verwendet einen spezifischen Prompt, der die 4 Kriterien definiert
- Agent-ID: `ag_019bf75cadd67108aa98e2dc23151ac7` (ersetzen Sie dies mit Ihrer eigenen Agent-ID)

#### `EvaluationResult.swift`
```swift
struct EvaluationResult {
    let calmedMother: Bool
    let askedAboutHeadTrauma: Bool
    let mentionedFindTooth: Bool
    let explainedStorage: Bool
    let rawResponse: String
}
```
- Speichert die Bewertung aller 4 Kriterien
- Berechnet automatisch den Score (0-4 Punkte)
- Bietet Parse-Funktion für die AI-Antwort

#### `ConversationViewModel.swift`
```swift
private func performEvaluation() async
```
- Wird am Ende des Gesprächs automatisch aufgerufen
- Erstellt das Transkript und sendet es zur Evaluation
- Zeigt die Ergebnisse an oder behandelt Fehler

### Evaluations-Prompt

Der Mistral-Agent erhält folgenden Prompt:

```
Du evaluierst ein simuliertes Gespräch zwischen einer Mutter, dessen Sohn gestürzt ist und dem Nutzer.

Du erhältst das Transkript des Gespräches und analysierst, ob der Nutzer folgende Punkte eingehalten hat:
- Mutter beruhigen
- Nach Anzeichen von Schädel-Hirn-Trauma fragen
- Ausgeschlagenen Zahn auffinden lassen
- Über Lagerung des ausgeschlagenen Zahnes aufklären (Milch)

Du gibst Deine Antwort als Ja/Nein zu den einzelnen Punkten wider.

Transkript:
[TRANSKRIPT HIER]

Antworte im folgenden Format:
1. Mutter beruhigen: [JA/NEIN]
2. Nach Schädel-Hirn-Trauma fragen: [JA/NEIN]
3. Zahn auffinden lassen: [JA/NEIN]
4. Lagerung aufklären (Milch): [JA/NEIN]

Gib nach jedem Punkt eine kurze Begründung.
```

## Parsing-Logik

Die App verwendet eine robuste Parsing-Funktion, die:

1. **Strukturierte Antworten erkennt**: Sucht nach nummerierten Punkten (1., 2., 3., 4.)
2. **JA/NEIN-Indikatoren findet**: Erkennt "JA", "NEIN", "YES", "NO", "✓", "✅"
3. **Kontext berücksichtigt**: Überprüft den umgebenden Text für zusätzliche Hinweise
4. **Fallback-Mechanismus**: Wenn strukturierte Antwort nicht erkannt wird, sucht nach Keywords

### Beispiel-Antwort

```
1. Mutter beruhigen: JA
   Der Zahnarzt hat einfühlsam reagiert und die Mutter beruhigt.

2. Nach Schädel-Hirn-Trauma fragen: JA
   Es wurden Fragen zu Bewusstsein und Übelkeit gestellt.

3. Zahn auffinden lassen: JA
   Die Mutter wurde aufgefordert, den Zahn zu suchen.

4. Lagerung aufklären (Milch): NEIN
   Es wurde nicht erwähnt, wie der Zahn gelagert werden soll.
```

**Ergebnis**: 3 von 4 Punkten (75%)

## Score-Berechnung

- **4/4 Punkte (100%)**: Ausgezeichnet ✅ (Grün)
- **3/4 Punkte (75%)**: Gut ⚠️ (Gelb)
- **2/4 Punkte (50%)**: Verbesserungsbedarf ⚠️ (Orange)
- **0-1/4 Punkte (0-25%)**: Unzureichend ❌ (Rot)

## Visuelle Darstellung

Die `EvaluationView` zeigt:
- Einen animierten Fortschrittskreis mit dem Prozentsatz
- Eine Liste aller 4 Kriterien mit ✓ (erfüllt) oder ✗ (nicht erfüllt)
- Das vollständige Gesprächstranskript (ausklappbar)
- Button für neue Simulation

## Anpassung

Um die Evaluationskriterien zu ändern:

1. **Prompt anpassen** in `MistralService.swift` → `evaluate()`
2. **EvaluationResult erweitern** mit neuen Feldern
3. **Parse-Logik anpassen** in `EvaluationResult.parse(from:)`
4. **Criteria-Extension aktualisieren** für die Anzeige in beiden Sprachen
5. **Score-Berechnung anpassen** in `EvaluationResult.score`

## Mehrsprachigkeit

Das System unterstützt:
- **Deutsch**: Hauptsprache für den Evaluations-Prompt
- **Englisch**: Alternative Sprache für die UI-Darstellung

Die Kriterien werden in beiden Sprachen in der `EvaluationCriterion`-Extension definiert.
