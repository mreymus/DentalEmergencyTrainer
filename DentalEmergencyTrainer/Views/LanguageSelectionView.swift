import SwiftUI

struct LanguageSelectionView: View {
    let onLanguageSelected: (AppLanguage) -> Void
    
    @State private var selectedLanguage: AppLanguage?
    @State private var isAnimating = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Logo/Icon area
            VStack(spacing: 16) {
                Image(systemName: "cross.case.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(red: 0.2, green: 0.5, blue: 0.7), Color(red: 0.1, green: 0.4, blue: 0.6)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                
                Text("Dental Emergency\nTrainer")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.4))
            }
            .padding(.bottom, 20)
            
            // Subtitle
            Text("Wählen Sie die Sprache / Select Language")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            // Language buttons
            VStack(spacing: 16) {
                ForEach(AppLanguage.allCases, id: \.rawValue) { language in
                    LanguageButton(
                        language: language,
                        isSelected: selectedLanguage == language,
                        action: {
                            withAnimation(.spring(response: 0.3)) {
                                selectedLanguage = language
                            }
                        }
                    )
                }
            }
            .padding(.horizontal, 40)
            
            // Scenario information
            VStack(spacing: 12) {
                if let language = selectedLanguage {
                    Text(language == .german 
                        ? "Eine besorgte Mutter ruft in Ihrer Praxis an. Ihr 16-jähriger Sohn ist vom Skateboard gefallen und hat sich einen Zahn komplett ausgeschlagen."
                        : "A concerned mother is calling your practice. Her 16-year-old son fell off his skateboard and completely knocked out a tooth.")
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundColor(Color(red: 0.3, green: 0.4, blue: 0.5))
                        .lineLimit(nil)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white.opacity(0.7))
                        )
                        .padding(.horizontal, 20)
                        .transition(.scale.combined(with: .opacity))
                    
                    Image(systemName: "phone.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(red: 0.2, green: 0.6, blue: 0.4), Color(red: 0.15, green: 0.5, blue: 0.35)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: .green.opacity(0.3), radius: 8, x: 0, y: 4)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .animation(.spring(response: 0.4), value: selectedLanguage)
            
            Spacer()
            
            // Start button
            Button(action: {
                guard let language = selectedLanguage else { return }
                onLanguageSelected(language)
            }) {
                HStack {
                    Image(systemName: "phone.fill")
                    Text(selectedLanguage?.startSimulationTitle ?? "Start")
                }
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            selectedLanguage != nil
                            ? LinearGradient(
                                colors: [Color(red: 0.2, green: 0.6, blue: 0.4), Color(red: 0.15, green: 0.5, blue: 0.35)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            : LinearGradient(
                                colors: [Color.gray.opacity(0.5), Color.gray.opacity(0.4)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(color: selectedLanguage != nil ? .green.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
            }
            .disabled(selectedLanguage == nil)
            .padding(.horizontal, 40)
            .padding(.bottom, 8)
            
            // AI Support info
            Text("This app is supported by AI (Mistral).")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.bottom, 40)
        }
    }
}

struct LanguageButton: View {
    let language: AppLanguage
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Text(language.flagEmoji)
                    .font(.system(size: 32))
                
                Text(language.displayName)
                    .font(.title3)
                    .fontWeight(.medium)
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(Color(red: 0.2, green: 0.6, blue: 0.4))
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: isSelected ? Color(red: 0.2, green: 0.6, blue: 0.4).opacity(0.3) : Color.black.opacity(0.05),
                           radius: isSelected ? 8 : 4,
                           x: 0,
                           y: isSelected ? 4 : 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color(red: 0.2, green: 0.6, blue: 0.4) : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .foregroundColor(Color(red: 0.2, green: 0.3, blue: 0.4))
    }
}

#Preview {
    LanguageSelectionView(onLanguageSelected: { _ in })
}
