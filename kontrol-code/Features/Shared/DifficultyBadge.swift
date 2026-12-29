import SwiftUI

struct DifficultyBadge: View {
    let difficulty: ChallengeDifficulty

    var body: some View {
        Text(difficulty.badgeTitle)
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(.tint)
            .background(.tint.opacity(0.15), in: .capsule)
            .accessibilityLabel(Text("Dificultad: \(String(localized: difficulty.title))",
                                     comment: "VoiceOver label for the difficulty badge. The variable is the difficulty level."))
    }
}
