import SwiftUI

/// Revisión inteligente (boceto 03). Separa los resultados verificables (tests locales)
/// de las sugerencias del mentor, que son orientativas.
struct ReviewView: View {
    let challenge: Challenge

    @Environment(AppModel.self) private var model
    @AppStorage(MentorPreferences.enabledKey) private var mentorEnabled = false
    @AppStorage(MentorPreferences.providerKey) private var providerRawValue = MentorProviderKind.appleIntelligence.rawValue
    @State private var state: MentorState = .idle

    private var provider: MentorProviderKind {
        MentorProviderKind(rawValue: providerRawValue) ?? .appleIntelligence
    }

    /// Identifica la petición: si cambia el consentimiento o el proveedor, se repite.
    private struct ReviewTrigger: Equatable {
        var enabled: Bool
        var provider: MentorProviderKind
    }

    enum MentorState: Equatable {
        case idle
        case loading
        case loaded(MentorReview)
        case failed(String)
    }

    private var lastRun: (report: RunReport, code: String)? { model.lastRun(for: challenge.id) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Revisión de tu solución").font(.largeTitle.bold())
                    Text("\(challenge.title) · Swift").foregroundStyle(.secondary)
                }

                HStack(alignment: .top, spacing: 12) {
                    testsCard
                    mentorSummaryCard
                }

                mentorDetails

                HStack {
                    Button("Volver al editor", systemImage: "chevron.left") {
                        if !model.path.isEmpty { model.path.removeLast() }
                    }
                    if let next = model.catalog?.challenge(after: challenge.id) {
                        Button {
                            model.path = [.challenge(next.id)]
                        } label: {
                            Label("Siguiente reto", systemImage: "arrow.right")
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }

                Text("La IA aconseja. Los tests determinan el resultado funcional.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(24)
            .frame(maxWidth: 900, alignment: .leading)
        }
        .navigationTitle("Revisión")
        .task(id: ReviewTrigger(enabled: mentorEnabled, provider: provider)) {
            await requestReviewIfPossible()
        }
    }

    // MARK: - Tarjetas

    private var testsCard: some View {
        Card {
            CardLabel(text: LocalizedStringResource("RESULTADO DE TESTS LOCALES", comment: "Uppercase card title: result of the tests run on this Mac"))
            if let report = lastRun?.report {
                OutcomeHeadline(report: report)
                    .font(.title2.bold())
                Text("Verificado en tu Mac").foregroundStyle(.secondary)
            } else {
                Text("Sin ejecución").font(.title2.bold())
                Text("Ejecuta los tests antes de pedir revisión.").foregroundStyle(.secondary)
            }
        }
    }

    private var mentorSummaryCard: some View {
        Card {
            CardLabel(text: LocalizedStringResource("EVALUACIÓN DEL MENTOR", comment: "Uppercase card title: the AI mentor's assessment"))
            switch state {
            case .loaded(let review):
                Text(review.verdict).font(.title2.bold())
                Text("\(review.providerName) · Valoración orientativa").foregroundStyle(.secondary)
            case .loading:
                HStack {
                    ProgressView().controlSize(.small)
                    switch provider {
                    case .appleIntelligence:
                        Text("Analizando tu código en el Mac…")
                    case .localModel:
                        Text("Esperando al modelo local… La primera revisión puede tardar mientras se carga.")
                    }
                }
            case .failed:
                Text("No disponible").font(.title2.bold())
                Text("Puedes seguir practicando sin IA.").foregroundStyle(.secondary)
            case .idle:
                Text(mentorEnabled
                     ? LocalizedStringResource("Preparando…", comment: "Mentor card while the review is about to start")
                     : LocalizedStringResource("Mentor desactivado", comment: "Mentor card when the AI mentor is turned off"))
                    .font(.title2.bold())
                Text("Actívalo en Ajustes cuando quieras.").foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var mentorDetails: some View {
        switch state {
        case .loaded(let review):
            Card {
                Text("Lo que has hecho bien").font(.headline)
                ForEach(review.strengths, id: \.self) { strength in
                    Label(strength, systemImage: "checkmark")
                }
            }
            Card {
                Text("Una oportunidad de mejora").font(.headline).foregroundStyle(.tint)
                Text(review.improvement)
                Text("Caso límite: \(review.edgeCase)")
                Text("Pregunta para reflexionar: \(review.reflectionQuestion)")
                    .foregroundStyle(.secondary)
            }
        case .failed(let reason):
            Card {
                Label(reason, systemImage: "exclamationmark.triangle")
                rubricChecklist
            }
        case .idle where !mentorEnabled:
            Card {
                Text("Revisa tu código con la rúbrica").font(.headline)
                rubricChecklist
                Button("Configurar mentor", systemImage: "gearshape") {
                    model.selection = .settings
                }
            }
        case .idle, .loading:
            EmptyView()
        }
    }

    /// Alternativa sin IA: la rúbrica del reto como lista de autoevaluación.
    private var rubricChecklist: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(challenge.rubric, id: \.self) { item in
                Label(item, systemImage: "square")
            }
        }
    }

    // MARK: - Mentor

    private func requestReviewIfPossible() async {
        guard mentorEnabled else {
            state = .idle
            return
        }
        guard let lastRun else {
            state = .failed(String(localized: "Ejecuta los tests antes de pedir revisión.",
                                   comment: "Mentor error: the learner must run the tests before asking for a review"))
            return
        }
        let mentor = model.mentor(for: provider)
        if case .unavailable(let reason) = mentor.availability() {
            state = .failed(reason)
            return
        }
        state = .loading
        let request = MentorRequestBuilder.make(challenge: challenge, code: lastRun.code, report: lastRun.report)
        do {
            let review = try await mentor.review(request)
            // Una tarea cancelada (p. ej. al desactivar el mentor) no debe pisar el estado
            // que ya ha fijado la tarea nueva.
            guard !Task.isCancelled else { return }
            state = .loaded(review)
        } catch is CancellationError {
            return
        } catch let error as MentorError {
            guard !Task.isCancelled else { return }
            state = .failed(error.description)
        } catch {
            guard !Task.isCancelled else { return }
            state = .failed(error.localizedDescription)
        }
    }
}
