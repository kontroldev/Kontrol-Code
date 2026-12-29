import SwiftData
import SwiftUI

/// Mi progreso: resumen por ruta y retos empezados. Sustituye a "Mis soluciones" del boceto:
/// cada reto empezado guarda tu código y se abre desde aquí.
struct ProgressScreen: View {
    let catalog: ChallengeCatalog

    @Environment(AppModel.self) private var model
    @Query(sort: \ChallengeProgress.startedAt, order: .reverse) private var progressRecords: [ChallengeProgress]

    var body: some View {
        List {
            Section("Por ruta") {
                ForEach(ChallengeRoute.allCases) { route in
                    let ids = catalog.challenges(in: route).map(\.id)
                    let summary = ProgressSummary(statuses: statuses, challengeIDs: ids)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text(route.title).font(.headline)
                            Spacer()
                            Text("\(summary.completed) / \(summary.total)").monospacedDigit()
                        }
                        ProgressView(value: summary.fraction)
                            .accessibilityLabel("Progreso en \(route.title)")
                            .accessibilityValue("\(summary.completed) de \(summary.total)")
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

    private var statuses: [String: ProgressStatus] {
        Dictionary(progressRecords.map { ($0.challengeID, $0.status) }, uniquingKeysWith: { first, _ in first })
    }

    private var startedChallenges: [(challenge: Challenge, progress: ChallengeProgress)] {
        progressRecords.compactMap { record in
            catalog.challenge(id: record.challengeID).map { ($0, record) }
        }
    }

    private func detail(for progress: ChallengeProgress) -> String {
        var parts = ["\(progress.attempts) \(progress.attempts == 1 ? "intento" : "intentos")"]
        parts.append("\(progress.revealedHints) \(progress.revealedHints == 1 ? "pista" : "pistas")")
        if let completedAt = progress.completedAt {
            parts.append("completado el \(completedAt.formatted(date: .abbreviated, time: .omitted))")
        }
        return parts.joined(separator: " · ")
    }
}
