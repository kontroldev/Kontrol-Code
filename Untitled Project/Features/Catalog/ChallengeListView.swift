import SwiftData
import SwiftUI

/// Catálogo completo agrupado por ruta de aprendizaje.
struct ChallengeListView: View {
    let catalog: ChallengeCatalog

    @Environment(AppModel.self) private var model
    @Query private var progressRecords: [ChallengeProgress]

    private var statuses: [String: ProgressStatus] {
        Dictionary(progressRecords.map { ($0.challengeID, $0.status) }, uniquingKeysWith: { first, _ in first })
    }

    var body: some View {
        List {
            ForEach(ChallengeRoute.allCases) { route in
                let challenges = catalog.challenges(in: route)
                if !challenges.isEmpty {
                    Section {
                        ForEach(challenges) { challenge in
                            Button {
                                model.open(.challenge(challenge.id))
                            } label: {
                                ChallengeRow(challenge: challenge, status: statuses[challenge.id] ?? .available)
                            }
                            .buttonStyle(.plain)
                            .accessibilityIdentifier("challenge-\(challenge.id)")
                        }
                    } header: {
                        Text(route.title)
                    }
                }
            }
        }
        .navigationTitle("Retos")
    }
}
