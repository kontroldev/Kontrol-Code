import SwiftData
import SwiftUI

/// Mi progreso: resumen por ruta y retos empezados. Sustituye a "Mis soluciones" del boceto:
/// cada reto empezado guarda tu código y se abre desde aquí.
struct ProgressScreen: View {
    let catalog: ChallengeCatalog

    @Environment(AppModel.self) private var model
    @Query(sort: \ChallengeProgress.startedAt, order: .reverse) private var progressRecords: [ChallengeProgress]

    var body: some View {
        let statuses = Dictionary(
            progressRecords.map { ($0.challengeID, $0.status) },
            uniquingKeysWith: { first, _ in first }
        )
        let challengesByRoute = Dictionary(grouping: catalog.challenges, by: \.route)
        let challengesByID = Dictionary(uniqueKeysWithValues: catalog.challenges.map { ($0.id, $0) })
        let startedChallenges = progressRecords.compactMap { record in
            challengesByID[record.challengeID].map { (challenge: $0, progress: record) }
        }

        List {
            Section("Por ruta") {
                ForEach(ChallengeRoute.allCases) { route in
                    let ids = (challengesByRoute[route] ?? []).map(\.id)
                    let summary = ProgressSummary(statuses: statuses, challengeIDs: ids)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(route.title).font(.headline)
                            Spacer()
                            Text(verbatim: "\(summary.completed) / \(summary.total)").monospacedDigit()
                        }
                        ProgressView(value: summary.fraction)
                            .accessibilityLabel(Text("Progreso en \(String(localized: route.title))",
                                                     comment: "VoiceOver label for a route's progress bar. The variable is the route name."))
                            .accessibilityValue(Text("\(summary.completed) de \(summary.total)",
                                                     comment: "VoiceOver value for a progress bar. The first variable is completed challenges; the second is the total."))
                    }
                    .padding(.vertical, 4)
                }
            }

            Section("Tus soluciones") {
                if startedChallenges.isEmpty {
                    Text("Todavía no has empezado ningún reto.").foregroundStyle(.secondary)
                }
                ForEach(startedChallenges, id: \.challenge.id) { item in
                    Button {
                        model.open(.challenge(item.challenge.id))
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            ChallengeRow(challenge: item.challenge, status: item.progress.status)
                            Text(detail(for: item.progress))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.leading, 36)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .navigationTitle("Mi progreso")
    }

    private func detail(for progress: ChallengeProgress) -> String {
        // Las formas singular/plural se definen en el String Catalog (variaciones de plural).
        var parts = [
            String(localized: "\(progress.attempts) intentos",
                   comment: "Number of test runs for a challenge. The variable is the count; varies by plural."),
            String(localized: "\(progress.revealedHints) pistas",
                   comment: "Number of hints revealed for a challenge. The variable is the count; varies by plural."),
        ]
        if let completedAt = progress.completedAt {
            parts.append(String(localized: "completado el \(completedAt.formatted(date: .abbreviated, time: .omitted))",
                                comment: "Completion date of a challenge, lowercase because it follows other details. The variable is the date."))
        }
        return parts.joined(separator: " · ")
    }
}
