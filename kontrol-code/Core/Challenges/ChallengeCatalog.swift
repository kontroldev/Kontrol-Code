import Foundation

/// Errores de coherencia del catálogo completo.
nonisolated enum ChallengeCatalogError: Error, Equatable, Sendable, CustomStringConvertible {
    case empty
    case duplicateID(String)
    case duplicateNumber(Int)
    case nonContiguousNumbers(expected: Int, found: Int)
    case invalidFile(name: String, reason: String)

    var description: String {
        switch self {
        case .empty:
            String(localized: "El catálogo no contiene retos.",
                   comment: "Catalog error: no challenges were found in the app bundle")
        case .duplicateID(let id):
            String(localized: "Identificador de reto repetido: \(id).",
                   comment: "Catalog error. The variable is a challenge identifier that appears twice.")
        case .duplicateNumber(let number):
            String(localized: "Número de reto repetido: \(number).",
                   comment: "Catalog error. The variable is a challenge number that appears twice.")
        case .nonContiguousNumbers(let expected, let found):
            String(localized: "La numeración de retos debe ser consecutiva: se esperaba \(expected) y se encontró \(found).",
                   comment: "Catalog error. The first variable is the expected challenge number; the second is the one found.")
        case .invalidFile(let name, let reason):
            String(localized: "\(name): \(reason)",
                   comment: "Catalog error for a specific file. The first variable is the file name; the second is the reason.")
        }
    }
}

/// Catálogo inmutable y ordenado de retos.
nonisolated struct ChallengeCatalog: Sendable {
    /// Retos ordenados por `number`.
    let challenges: [Challenge]

    init(challenges: [Challenge]) throws(ChallengeCatalogError) {
        guard !challenges.isEmpty else { throw .empty }
        var ids = Set<String>()
        var numbers = Set<Int>()
        for challenge in challenges {
            guard ids.insert(challenge.id).inserted else { throw .duplicateID(challenge.id) }
            guard numbers.insert(challenge.number).inserted else { throw .duplicateNumber(challenge.number) }
        }
        let sorted = challenges.sorted { $0.number < $1.number }
        for (index, challenge) in sorted.enumerated() where challenge.number != index + 1 {
            throw .nonContiguousNumbers(expected: index + 1, found: challenge.number)
        }
        self.challenges = sorted
    }

    var count: Int { challenges.count }

    func challenge(id: String) -> Challenge? {
        challenges.first { $0.id == id }
    }

    func challenges(in route: ChallengeRoute) -> [Challenge] {
        challenges.filter { $0.route == route }
    }

    /// Reto siguiente en el orden del catálogo, o `nil` si es el último.
    func challenge(after id: String) -> Challenge? {
        guard let index = challenges.firstIndex(where: { $0.id == id }),
              challenges.indices.contains(index + 1) else { return nil }
        return challenges[index + 1]
    }
}

/// Carga los archivos `.challenge` incluidos como recursos de la app.
nonisolated enum ChallengeCatalogLoader {
    static let fileExtension = "challenge"

    /// Los retos están localizados (`es.lproj`, `en.lproj`…): se cargan los del idioma
    /// en el que se muestra la app. Los identificadores son iguales en todos los idiomas,
    /// así que el progreso guardado no depende del idioma.
    static func load(from bundle: Bundle = .main) throws(ChallengeCatalogError) -> ChallengeCatalog {
        let localization = bundle.preferredLocalizations.first
        var urls = bundle.urls(forResourcesWithExtension: fileExtension, subdirectory: nil, localization: localization) ?? []
        if urls.isEmpty {
            urls = bundle.urls(forResourcesWithExtension: fileExtension, subdirectory: nil) ?? []
        }
        return try load(urls: urls)
    }

    static func load(urls: [URL]) throws(ChallengeCatalogError) -> ChallengeCatalog {
        var challenges: [Challenge] = []
        for url in urls.sorted(by: { $0.lastPathComponent < $1.lastPathComponent }) {
            let name = url.lastPathComponent
            let text: String
            do {
                text = try String(contentsOf: url, encoding: .utf8)
            } catch {
                throw .invalidFile(name: name, reason: String(localized: "no se pudo leer (\(error.localizedDescription))",
                                                              comment: "Catalog error reason, lowercase. The variable is the system error message."))
            }
            do {
                challenges.append(try ChallengeFileParser.parse(text))
            } catch {
                throw .invalidFile(name: name, reason: error.description)
            }
        }
        return try ChallengeCatalog(challenges: challenges)
    }
}
