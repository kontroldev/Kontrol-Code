import SwiftData
import SwiftUI

/// Inicio y catálogo (boceto 01): siguiente paso, progreso y exploración por ruta.
struct HomeView: View {
    let catalog: ChallengeCatalog

    @Environment(AppModel.self) private var model
    @Query private var progressRecords: [ChallengeProgress]
    @State private var route: ChallengeRoute = .fundamentos

    private var statuses: [String: ProgressStatus] {
        Dictionary(progressRecords.map { ($0.challengeID, $0.status) }, uniquingKeysWith: { first, _ in first })
    }

    private var summary: ProgressSummary {
        ProgressSummary(statuses: statuses, challengeIDs: catalog.challenges.map(\.id))
    }

    private var nextChallenge: Challenge? {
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
        return NextStepPlanner.next(orderedIDs: catalog.challenges.map(\.id), entries: entries)
            .flatMap(catalog.challenge(id:))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Tu siguiente paso").font(.largeTitle.bold())
                    Text("Continúa tu ruta de aprendizaje de Swift.").foregroundStyle(.secondary)
                }

                HStack(alignment: .top, spacing: 16) {
                    nextStepCard
                    progressCard.frame(maxWidth: 280)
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
                    ForEach(catalog.challenges(in: route)) { challenge in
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

    @ViewBuilder
    private var nextStepCard: some View {
        Card {
            if let next = nextChallenge {
                let status = statuses[next.id] ?? .available
                Text(status == .inProgress ? "EN CURSO" : "SIGUIENTE")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.tint)
                Text(next.title).font(.title.bold())
                Text(next.summary).foregroundStyle(.secondary)
                Button {
                    model.openChallenge(next.id, from: .home)
                } label: {
                    Label(status == .inProgress ? "Continuar reto" : "Empezar reto", systemImage: "arrow.right")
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

    private var progressCard: some View {
        Card {
            CardLabel(text: "Tu progreso")
            Text("\(summary.completed) / \(summary.total)")
                .font(.largeTitle.bold().monospacedDigit())
                .accessibilityIdentifier("progressCount")
            ProgressView(value: summary.fraction)
                .accessibilityLabel("Progreso de la ruta Swift")
                .accessibilityValue("\(summary.completed) de \(summary.total) retos completados")
            Text("\(summary.percentText) de la ruta Swift").foregroundStyle(.secondary)
        }
    }
}
