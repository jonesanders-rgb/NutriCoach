import SwiftUI

struct SuggestionsListView: View {
    let suggestionService: SuggestionService

    var body: some View {
        List {
            if suggestionService.suggestions.isEmpty {
                ContentUnavailableView(
                    "No Suggestions",
                    systemImage: "sparkles",
                    description: Text("Log some food and check back for personalized tips")
                )
            } else {
                ForEach(suggestionService.suggestions) { suggestion in
                    SuggestionCard(suggestion: suggestion) {
                        Task { try? await suggestionService.dismiss(id: suggestion.id) }
                    }
                }
            }
        }
        .listStyle(.plain)
        .navigationTitle("Suggestions")
        .task { try? await suggestionService.fetchSuggestions() }
        .refreshable { try? await suggestionService.fetchSuggestions() }
    }
}

struct SuggestionCard: View {
    let suggestion: SuggestionDTO
    let onDismiss: () -> Void

    private var icon: String {
        switch suggestion.type {
        case "encouragement": return "hand.thumbsup.fill"
        case "warning": return "exclamationmark.triangle.fill"
        case "tip": return "lightbulb.fill"
        case "insight": return "chart.bar.fill"
        case "adjustment": return "slider.horizontal.3"
        default: return "sparkles"
        }
    }

    private var color: Color {
        switch suggestion.type {
        case "encouragement": return Theme.Colors.success
        case "warning": return Theme.Colors.warning
        case "tip": return Theme.Colors.accent
        case "insight": return Theme.Colors.primary
        default: return Theme.Colors.secondary
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.sm) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(color)
                Text(suggestion.title)
                    .font(Theme.Fonts.headline)
                Spacer()
                Button { onDismiss() } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Theme.Colors.textSecondary)
                }
            }
            Text(suggestion.message)
                .font(Theme.Fonts.body)
                .foregroundStyle(Theme.Colors.textSecondary)

            if let priority = suggestion.priority as String? {
                HStack {
                    Text(priority.capitalized)
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(color.opacity(0.15))
                        .clipShape(Capsule())
                    Spacer()
                    if let date = suggestion.createdAt {
                        Text(date.prefix(10))
                            .font(.caption2)
                            .foregroundStyle(Theme.Colors.textSecondary)
                    }
                }
            }
        }
        .padding(Theme.Spacing.md)
        .background(color.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.md))
    }
}
