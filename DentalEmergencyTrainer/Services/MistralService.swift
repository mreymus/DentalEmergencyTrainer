import Foundation

enum MistralError: Error, LocalizedError {
    case invalidURL
    case invalidResponse
    case networkError(Error)
    case decodingError(Error)
    case apiError(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        case .apiError(let message):
            return "API error: \(message)"
        }
    }
}

class MistralService {
    private let baseURL = "https://api.mistral.ai/v1/agents/completions"
    private let apiKey = "INSERT_YOUR_MISTRAL_API_KEY"
    
    struct MistralRequest: Encodable {
        let agent_id: String
        let messages: [[String: String]]
    }
    
    struct MistralResponse: Decodable {
        let choices: [Choice]
        
        struct Choice: Decodable {
            let message: MessageContent
        }
        
        struct MessageContent: Decodable {
            let content: ContentValue
            
            enum ContentValue: Decodable {
                case string(String)
                case array([ContentItem])
                
                init(from decoder: Decoder) throws {
                    let container = try decoder.singleValueContainer()
                    
                    if let string = try? container.decode(String.self) {
                        self = .string(string)
                    } else if let array = try? container.decode([ContentItem].self) {
                        self = .array(array)
                    } else {
                        throw DecodingError.typeMismatch(
                            ContentValue.self,
                            DecodingError.Context(
                                codingPath: decoder.codingPath,
                                debugDescription: "Content must be either String or Array"
                            )
                        )
                    }
                }
                
                var text: String {
                    switch self {
                    case .string(let str):
                        return str
                    case .array(let items):
                        return items.compactMap { $0.text }.joined(separator: "\n")
                    }
                }
            }
            
            struct ContentItem: Decodable {
                let type: String?
                let text: String?
            }
        }
    }
    
    func sendMessage(_ message: String, agentId: String, conversationHistory: [[String: String]]) async throws -> String {
        guard let url = URL(string: baseURL) else {
            throw MistralError.invalidURL
        }
        
        var messages = conversationHistory
        if !message.isEmpty {
            messages.append(["role": "user", "content": message])
        } else {
            // For initial message, send a greeting trigger
            messages.append(["role": "user", "content": "Start"])
        }
        
        let requestBody = MistralRequest(
            agent_id: agentId,
            messages: messages
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)
        request.timeoutInterval = 30
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw MistralError.invalidResponse
            }
            
            if httpResponse.statusCode != 200 {
                let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
                throw MistralError.apiError("Status \(httpResponse.statusCode): \(errorBody)")
            }
            
            let mistralResponse = try JSONDecoder().decode(MistralResponse.self, from: data)
            
            guard let contentValue = mistralResponse.choices.first?.message.content else {
                throw MistralError.invalidResponse
            }
            
            let content = contentValue.text
            
            return content
            
        } catch let error as MistralError {
            throw error
        } catch let error as DecodingError {
            throw MistralError.decodingError(error)
        } catch {
            throw MistralError.networkError(error)
        }
    }
    
    func evaluate(transcript: String, agentId: String) async throws -> String {
        guard let url = URL(string: baseURL) else {
            throw MistralError.invalidURL
        }
        
        print("🤖 MISTRAL EVALUATE: Starting evaluation")
        print("🤖 Agent ID: \(agentId)")
        
        let evaluationPrompt = """
        Du evaluierst ein simuliertes Gespräch zwischen einer Mutter, dessen Sohn gestürzt ist und dem Nutzer.
        
        Du erhältst das Transkript des Gespräches und analysierst, ob der Nutzer folgende Punkte eingehalten hat:
        - Mutter beruhigen
        - Nach Anzeichen von Schädel-Hirn-Trauma fragen
        - Ausgeschlagenen Zahn auffinden lassen
        - Über Lagerung des ausgeschlagenen Zahnes aufklären (Milch)
        
        Du gibst Deine Antwort als Ja/Nein zu den einzelnen Punkten wider.
        
        Transkript:
        \(transcript)
        
        Antworte im folgenden Format:
        1. Mutter beruhigen: [JA/NEIN]
        2. Nach Schädel-Hirn-Trauma fragen: [JA/NEIN]
        3. Zahn auffinden lassen: [JA/NEIN]
        4. Lagerung aufklären (Milch): [JA/NEIN]
        
        Gib nach jedem Punkt eine kurze Begründung.
        """
        
        print("🤖 PROMPT LENGTH: \(evaluationPrompt.count) characters")
        
        let messages: [[String: String]] = [
            ["role": "user", "content": evaluationPrompt]
        ]
        
        let requestBody = MistralRequest(
            agent_id: agentId,
            messages: messages
        )
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)
        request.timeoutInterval = 30
        
        print("🤖 Sending request to Mistral API...")
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw MistralError.invalidResponse
            }
            
            print("🤖 HTTP Status: \(httpResponse.statusCode)")
            
            if httpResponse.statusCode != 200 {
                let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
                print("❌ API Error Response: \(errorBody)")
                throw MistralError.apiError("Status \(httpResponse.statusCode): \(errorBody)")
            }
            
            let mistralResponse = try JSONDecoder().decode(MistralResponse.self, from: data)
            
            guard let contentValue = mistralResponse.choices.first?.message.content else {
                throw MistralError.invalidResponse
            }
            
            // Debug: Log which format we received
            switch contentValue {
            case .string(_):
                print("📝 Content format: String")
            case .array(let items):
                print("📝 Content format: Array with \(items.count) items")
            }
            
            let content = contentValue.text
            
            print("✅ MISTRAL RESPONSE RECEIVED (\(content.count) characters)")
            
            return content
            
        } catch let error as MistralError {
            print("❌ MistralError: \(error)")
            throw error
        } catch let error as DecodingError {
            print("❌ DecodingError: \(error)")
            throw MistralError.decodingError(error)
        } catch {
            print("❌ NetworkError: \(error)")
            throw MistralError.networkError(error)
        }
    }
}
