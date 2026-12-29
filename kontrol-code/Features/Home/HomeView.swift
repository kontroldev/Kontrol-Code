import SwiftData
import SwiftUI

/// Inicio y catálogo (boceto 01): siguiente paso, progreso y exploración por ruta.
struct HomeView: View {
    let catalog: ChallengeCatalog

    @Environment(AppModel.self) private var model
    @Query private var progressRecords: [ChallengeProgress]
    @State private var route: ChallengeRoute = .fundamentos

    var body: some View {
        let statuses = Dictionary(
            progressRecords.map { record in
                (record.challengeID, record.status)
            },
            uniquingKeysWith: { first, _ in first }
        )
        let challengeIDs = catalog.challenges.map(\.id)
        let summary = ProgressSummary(statuses: statuses, challengeIDs: challengeIDs)
        let entries = Dictionary(
            progressRecords.map { record in
                (record.challengeID, NextStepPlanner.Entry(
                    challengeID: record.challengeID,
                    status: record.status,
                    lastActivity: record.lastRunAt ?? record.startedAt
                ))
            },
            uniquingKeysWith: { first, _ in first }
        )
        let nextChallengeID = NextStepPlanner.next(orderedIDs: challengeIDs, entries: entries)
        let nextChallenge = nextChallengeID.flatMap(catalog.challenge(id:))
        let visibleChallenges = catalog.challenges(in: route)

        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tu siguiente paso").font(.largeTitle.bold())
                    Text("Continúa tu ruta de aprendizaje de Swift.").foregroundStyle(.secondary)
                }

                HStack(alignment: .top, spacing: 16) {
                    HomeNextStepCard(
                        challenge: nextChallenge,
                        status: nextChallenge.flatMap { statuses[$0.id] } ?? .available,
                        onSelect: { model.openChallenge($0, from: .home) }
                    )
                    HomeProgressCard(summary: summary)
                        .frame(maxWidth: 280)
                }

                HStack {
                    Text("Explorar retos").font(.title2.bold())
                    Spacer()
                    Picker("Ruta", selection: $route) {
                        ForEach(ChallengeRoute.allCases) { route in
                            Text(route.title).tag(route)
                        }
                    }
                    .pickerStyle(.menu)
                    .fixedSize()
                }

                VStack(spacing: 8) {
                    ForEach(visibleChallenges) { challenge in
                        Button {
                            model.openChallenge(challenge.id, from: .home)
                        } label: {
                            ChallengeRow(challenge: challenge, status: statuses[challenge.id] ?? .available)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(.background.secondary, in: .rect(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(24)
            .frame(maxWidth: 1000, alignment: .leading)
        }
        .navigationTitle("Inicio")
    }
}

private struct HomeNextStepCard: View {
    let challenge: Challenge?
    let status: ProgressStatus
    let onSelect: (String) -> Void

    var body: some View {
        Card {
            if let challenge {
                Text(status == .inProgress
                     ? LocalizedStringResource("EN CURSO", comment: "Uppercase label on the next-step card for a challenge already started")
                     : LocalizedStringResource("SIGUIENTE", comment: "Uppercase label on the next-step card for the next challenge to start"))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.tint)
                Text(challenge.title).font(.title.bold())
                Text(challenge.summary).foregroundStyle(.secondary)
                Button {
                    onSelect(challenge.id)
                } label: {
                    Label {
                        Text(status == .inProgress
                             ? LocalizedStringResource("Continuar reto", comment: "Button to resume a started challenge")
                             : LocalizedStringResource("Empezar reto", comment: "Button to start a new challenge"))
                    } icon: {
                        Image(systemName: "arrow.right")
                    }
                }
                .buttonStyle(.borderedProminent)
                .padding(.top, 4)
                .accessibilityIdentifier("continueButton")
            } else {
                Text("¡Ruta completada!").font(.title.bold())
                Text("Has superado todos los retos disponibles. Puedes repetirlos para probar otros enfoques.")
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct HomeProgressCard: View {
    let summary: ProgressSummary

    var body: some View {
        Card {
            CardLabel(text: LocalizedStringResource("TU PROGRESO", comment: "Uppercase card title: your progress"))
            Text(verbatim: "\(summary.completed) / \(summary.total)")
                .font(.largeTitle.bold().monospacedDigit())
                .accessibilityIdentifier("progressCount")
            ProgressView(value: summary.fraction)
                .accessibilityLabel("Progreso de la ruta Swift")
                .accessibilityValue("\(summary.completed) de \(summary.total) retos completados")
            Text("\(summary.fraction.formatted(.percent.precision(.fractionLength(0)))) de la ruta Swift",
                 comment: "Below the progress bar. The variable is the completed percentage, e.g. 25%.")
                .foregroundStyle(.secondary)
        }
    }
}
