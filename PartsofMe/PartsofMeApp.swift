import SwiftUI
import SwiftData

@main
struct PartsofMeApp: App {
    let container: ModelContainer

    init() {
        let schema = Schema([Part.self, PartConnection.self, JournalEntry.self, CheckInSnapshot.self])
        let config = ModelConfiguration(schema: schema, cloudKitDatabase: .automatic)
        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            // If CloudKit container fails (e.g. schema migration), fall back to local-only
            print("CloudKit container failed: \(error). Falling back to local storage.")
            let fallbackConfig = ModelConfiguration(schema: schema, cloudKitDatabase: .none)
            do {
                container = try ModelContainer(for: schema, configurations: [fallbackConfig])
            } catch {
                fatalError("Failed to configure SwiftData container: \(error)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(container)
    }
}
