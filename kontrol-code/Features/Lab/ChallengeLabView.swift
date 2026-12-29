import SwiftData
import SwiftUI

/// Laboratorio de código (boceto 02): enunciado, editor y resultados de tests.
struct ChallengeLabView: View {
    let challenge: Challenge

    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var modelContext
    @Query private var progressRecords: [ChallengeProgress]

    @State private var code = ""
    @State private var hasLoaded = false
    @State private var showsResetConfirmation = false

    init(challenge: Challenge) {
        self.challenge = challenge
        let id = challenge.id
        _progressRecords = Query(filter: #Predicate<ChallengeProgress> { $0.challengeID == id })
    }

    private var progress: ChallengeProgress? { progressRecords.first }
    private var store: ProgressStore { ProgressStore(context: modelContext) }
    private var lastRun: (report: RunReport, code: String)? { model.lastRun(for: challenge.id) }
    private var isRunningThis: Bool { model.runningChallengeID == challenge.id }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            HSplitView {
                statementPanel
                    .frame(minWidth: 260, idealWidth: 340)
                VSplitView {
                    editorPanel
                        .frame(minHeight: 200)
                    RunResultsView(
                        report: lastRun?.report,
                        isRunning: isRunningThis,
                        isOutdated: lastRun.map { $0.code != code } ?? false
                    )
                    .frame(minHeight: 140, idealHeight: 200)
                }
                .frame(minWidth: 380)
            }
        }
        .padding(20)
        .navigationTitle(challenge.title)
        .task {
            guard !hasLoaded else { return }
            code = store.startIfNeeded(challenge).code
            hasLoaded = true
        }
        .task(id: code) {
            // Guardado diferido: evita escribir en disco con cada pulsación.
            guard hasLoaded else { return }
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            store.saveCode(code, for: challenge)
        }
        .onDisappear {
            if hasLoaded { store.saveCode(code, for: challenge) }
        }
        .confirmationDialog(
            "¿Restablecer el código inicial?",
            isPresented: $showsResetConfirmation
        ) {
            Button("Restablecer", role: .destructive) {
                code = challenge.starterCode
                store.resetCode(for: challenge)
            }
        } message: {
            Text("Perderás los cambios de este reto. Tu progreso y tus intentos se conservan.")
        }
    }

    // MARK: - Cabecera

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(challenge.title).font(.largeTitle.bold())
                HStack(spacing: 8) {
                    DifficultyBadge(difficulty: challenge.difficulty)
                    Text("\(String(localized: challenge.route.title)) · Reto \(challenge.number.formatted(.number.precision(.integerLength(2))))",
                         comment: "Lab header. The first variable is the learning route name; the second is the two-digit challenge number.")
                        .foregroundStyle(.secondary)
                    if let progress {
                        StatusLabel(status: progress.status).font(.callout)
                    }
                }
            }
            Spacer()
            Button {
                store.revealNextHint(for: challenge)
            } label: {
                Label("Pista (\(revealedHints)/\(challenge.hints.count))", systemImage: "lightbulb")
            }
            .disabled(revealedHints >= challenge.hints.count || !hasLoaded)
            .help(revealedHints >= challenge.hints.count
                  ? Text("Ya has visto todas las pistas", comment: "Tooltip on the hint button when no hints are left")
                  : Text("Muestra la siguiente pista", comment: "Tooltip on the hint button"))
            .accessibilityLabel(Text("Mostrar pista, \(revealedHints) de \(challenge.hints.count) vistas",
                                     comment: "VoiceOver label for the hint button. The first variable is hints seen; the second is the total."))
            .accessibilityIdentifier("hintButton")

            Button {
                runTests()
            } label: {
                Label("Ejecutar tests", systemImage: "play.fill")
            }
            .keyboardShortcut("r", modifiers: .command)
            .disabled(model.isRunning || !hasLoaded)
            .accessibilityIdentifier("runTestsButton")

            Button {
                store.saveCode(code, for: challenge)
                model.open(.review(challenge.id))
            } label: {
                Label("Pedir revisión", systemImage: "text.bubble")
            }
            .buttonStyle(.borderedProminent)
            .disabled(!canRequestReview)
            .help(canRequestReview
                  ? Text("Revisa tu solución", comment: "Tooltip on the review button")
                  : Text("Ejecuta los tests con tu código actual para poder pedir revisión", comment: "Tooltip on the disabled review button"))
            .accessibilityIdentifier("reviewButton")
        }
    }

    /// La revisión se basa en resultados reales: exige una ejecución del código actual.
    private var canRequestReview: Bool {
        guard let lastRun, !model.isRunning else { return false }
        return lastRun.code == code && ProgressRules.countsAsAttempt(lastRun.report.outcome)
    }

    // MARK: - Enunciado

    private var revealedHints: Int {
        min(progress?.revealedHints ?? 0, challenge.hints.count)
    }

    private var statementPanel: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Enunciado").font(.title2.bold())
                    MarkdownView(challenge.statement)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Objetivos").font(.headline)
                        ForEach(challenge.objectives, id: \.self) { objective in
                            Label(objective, systemImage: "target")
                        }
                    }

                    if revealedHints > 0 {
                        hintsSection
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .onChange(of: revealedHints) { _, newValue in
                // Lleva la vista a la pista recién revelada para que no quede fuera de pantalla.
                withAnimation { proxy.scrollTo(HintAnchor(index: newValue - 1), anchor: .bottom) }
            }
        }
        .background(.background.secondary, in: .rect(cornerRadius: 12))
    }

    private struct HintAnchor: Hashable {
        let index: Int
    }

    private var hintsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Pistas").font(.headline)
            ForEach(Array(challenge.hints.prefix(revealedHints).enumerated()), id: \.offset) { index, hint in
                VStack(alignment: .leading, spacing: 2) {
                    Text(index == 0
                         ? LocalizedStringResource("Pista conceptual", comment: "Title of the first, conceptual hint")
                         : LocalizedStringResource("Pista \(index + 1)", comment: "Title of a later hint. The variable is the hint number."))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tint)
                    Text(hint).fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.tint.opacity(0.08), in: .rect(cornerRadius: 8))
                .id(HintAnchor(index: index))
            }
            if revealedHints >= challenge.hints.count {
                Text("Ya has visto todas las pistas. La solución completa no se muestra: ¡tú puedes!")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Editor

    private var editorPanel: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Solution.swift").font(.headline).foregroundStyle(.tint)
                Spacer()
                Text("Swift").foregroundStyle(.secondary)
                Button("Restablecer", systemImage: "arrow.counterclockwise") {
                    showsResetConfirmation = true
                }
                .labelStyle(.iconOnly)
                .help("Restablecer el código inicial")
                .accessibilityLabel("Restablecer el código inicial")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            Divider()
            CodeEditor(text: $code, accessibilityLabel: String(localized: "Editor de código de \(challenge.title)",
                                                               comment: "VoiceOver label for the code editor. The variable is the challenge title."))
        }
        .clipShape(.rect(cornerRadius: 12))
        .overlay { RoundedRectangle(cornerRadius: 12).strokeBorder(.separator) }
    }

    // MARK: - Acciones

    private func runTests() {
        let codeToRun = code
        store.saveCode(codeToRun, for: challenge)
        Task {
            guard let report = await model.run(challenge, code: codeToRun) else { return }
            store.record(report, for: challenge)
        }
    }
}
