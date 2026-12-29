import Foundation
import OSLog
import SwiftData

/// Primera versión del esquema de progreso. Es idéntica al modelo publicado antes de versionar,
/// así que los almacenes existentes se abren sin migración.
///
/// Para cambiar el modelo: crear `ProgressSchemaV2` con la nueva clase, añadirlo a
/// `ProgressMigrationPlan.schemas` con su `MigrationStage` y mover el alias `ChallengeProgress`.
nonisolated enum ProgressSchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
    static var models: [any PersistentModel.Type] { [ChallengeProgress.self] }
}

nonisolated enum ProgressMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [ProgressSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}

/// Crea el contenedor de progreso.
nonisolated enum ProgressContainerFactory {
    struct Result {
        let container: ModelContainer
        /// `true` si no se pudo abrir el almacén en disco y se usa uno en memoria:
        /// el progreso de esta sesión no se guardará.
        let isTemporary: Bool
    }

    static func make(inMemory: Bool) -> Result {
        let schema = Schema(versionedSchema: ProgressSchemaV1.self)
        do {
            let container = try ModelContainer(
                for: schema,
                migrationPlan: ProgressMigrationPlan.self,
                configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
            )
            return Result(container: container, isTemporary: false)
        } catch {
            ProgressStore.logger.error("No se pudo abrir el almacén de progreso: \(error.localizedDescription, privacy: .public)")
        }
        // Si el almacén está dañado, la app sigue funcionando en memoria en lugar de cerrarse,
        // y la interfaz avisa de que el progreso no se guardará.
        do {
            let container = try ModelContainer(
                for: schema,
                configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
            )
            return Result(container: container, isTemporary: !inMemory)
        } catch {
            fatalError("No se pudo crear el almacén de progreso: \(error)")
        }
    }
}
