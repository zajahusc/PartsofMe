import SwiftUI
import SwiftData

// MARK: - Main Tab View
// Hub for navigating between the interactive canvas, parts list, check-ins, journal, and guide.

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            // MARK: Map — the interactive diagram
            SystemCanvasView()
                .tabItem {
                    Label("Map", systemImage: "map")
                }
                .tag(0)

            // MARK: System — browse parts & links
            PartsListView()
                .tabItem {
                    Label("System", systemImage: "circle.grid.cross.fill")
                }
                .tag(1)

            // MARK: Check-In — snapshot your system state
            CheckInView()
                .tabItem {
                    Label("Check-In", systemImage: "heart.text.clipboard")
                }
                .tag(2)

            // MARK: Journal — freeform reflections
            JournalListView()
                .tabItem {
                    Label("Journal", systemImage: "book")
                }
                .tag(3)

            // MARK: Guide — IFS education & tips
            IFSGuideView()
                .tabItem {
                    Label("Guide", systemImage: "lightbulb")
                }
                .tag(4)
        }
    }
}
