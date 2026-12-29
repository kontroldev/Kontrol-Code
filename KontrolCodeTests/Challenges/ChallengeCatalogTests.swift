import Foundation
import Testing
@testable import KontrolCode

@Suite("Catálogo de retos")
struct ChallengeCatalogTests {
    @Test("Ordena los retos por número")
    func sortsByNumber() throws {
        let catalog = try ChallengeCatalog(challenges: [
            Fixtures.challenge(id: "b", number: 2),
            Fixtures.challenge(id: "a", number: 1),
        ])
        #expect(catalog.challenges.map(\.id) == ["a", "b"])
    }

    @Test("Rechaza un catálogo vacío")
    func rejectsEmpty() {
        #expect(throws: ChallengeCatalogError.empty) { try ChallengeCatalog(challenges: []) }
    }

    @Test("Rechaza identificadores repetidos")
    func rejectsDuplicateIDs() throws {
        let challenges = [try Fixtures.challenge(id: "a", number: 1), try Fixtures.challenge(id: "a", number: 2)]
        #expect(throws: ChallengeCatalogError.duplicateID("a")) { try ChallengeCatalog(challenges: challenges) }
    }

    @Test("Rechaza números repetidos")
    func rejectsDuplicateNumbers() throws {
        let challenges = [try Fixtures.challenge(id: "a", number: 1), try Fixtures.challenge(id: "b", number: 1)]
        #expect(throws: ChallengeCatalogError.duplicateNumber(1)) { try ChallengeCatalog(challenges: challenges) }
    }

    @Test("Exige una numeración consecutiva desde 1")
    func rejectsGaps() throws {
        let challenges = [try Fixtures.challenge(id: "a", number: 1), try Fixtures.challenge(id: "c", number: 3)]
        #expect(throws: ChallengeCatalogError.nonContiguousNumbers(expected: 2, found: 3)) {
            try ChallengeCatalog(challenges: challenges)
        }
    }

    @Test("Devuelve el reto siguiente y nil tras el último")
    func nextChallenge() throws {
        let catalog = try ChallengeCatalog(challenges: [
            Fixtures.challenge(id: "a", number: 1),
            Fixtures.challenge(id: "b", number: 2),
        ])
        #expect(catalog.challenge(after: "a")?.id == "b")
        #expect(catalog.challenge(after: "b") == nil)
        #expect(catalog.challenge(after: "no-existe") == nil)
    }

    @Test("Informa del archivo que no se puede leer")
    func reportsInvalidFile() throws {
        let directory = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appending(path: "roto.challenge")
        try "::: meta\n{}".write(to: url, atomically: true, encoding: .utf8)
        #expect {
            try ChallengeCatalogLoader.load(urls: [url])
        } throws: { error in
            guard case .invalidFile(let name, _) = error as? ChallengeCatalogError else { return false }
            return name == "roto.challenge"
        }
    }
}

/// Comprueba el contenido real incluido en la app (Product Discovery p.3 y p.7).
@Suite("Contenido de lanzamiento")
struct BundledCatalogTests {
    let catalog: ChallengeCatalog

    init() throws {
        catalog = try ChallengeCatalogLoader.load(from: .main)
    }

    @Test("Incluye 20 retos")
    func twentyChallenges() {
        #expect(catalog.count == 20)
    }

    @Test("Reparte los retos por ruta según el currículo (6/6/6/2)")
    func routeDistribution() {
        #expect(catalog.challenges(in: .fundamentos).count == 6)
        #expect(catalog.challenges(in: .idiomatico).count == 6)
        #expect(catalog.challenges(in: .avanzado).count == 6)
        #expect(catalog.challenges(in: .testing).count == 2)
    }

    @Test("Todos los retos tienen procedencia, licencia, rúbrica y pistas graduales")
    func editorialRules() {
        for challenge in catalog.challenges {
            #expect(!challenge.origin.author.isEmpty, "\(challenge.id)")
            #expect(!challenge.origin.license.isEmpty, "\(challenge.id)")
            #expect(challenge.hints.count >= 2, "\(challenge.id)")
            #expect(!challenge.rubric.isEmpty, "\(challenge.id)")
        }
    }

    @Test("La plantilla inicial nunca es la solución de referencia")
    func starterIsNotSolution() {
        for challenge in catalog.challenges {
            #expect(challenge.starterCode != challenge.referenceSolution, "\(challenge.id)")
        }
    }

    @Test("Los retos de Fundamentos son de nivel principiante")
    func fundamentalsAreBeginner() {
        #expect(catalog.challenges(in: .fundamentos).allSatisfy { $0.difficulty == .principiante })
    }
}
