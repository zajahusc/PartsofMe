import SwiftUI
import SwiftData

// MARK: - Sort Options

private enum PartSortOption: String, CaseIterable {
    case name = "Name"
    case role = "Role"
    case percentage = "Presence"
    case newest = "Newest"
    case oldest = "Oldest"
}

private enum LinkSortOption: String, CaseIterable {
    case relationship = "Type"
    case strength = "Strength"
    case newest = "Newest"
}

// MARK: - Parts Hub View
// Top-level view with swipeable "Parts / Links / Mapped" tabs.

struct PartsListView: View {
    @State private var selectedTab = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Segmented header
                segmentedHeader

                // Swipeable pages
                TabView(selection: $selectedTab) {
                    PartsTab()
                        .tag(0)
                    LinksTab()
                        .tag(1)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.25), value: selectedTab)
            }
            .navigationTitle(tabTitle)
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var tabTitle: String {
        switch selectedTab {
        case 0: return "Parts"
        case 1: return "Links"
        default: return "System"
        }
    }

    private var segmentedHeader: some View {
        HStack(spacing: 0) {
            tabButton("Parts", icon: "person.3", tag: 0)
            tabButton("Links", icon: "link", tag: 1)
        }
        .padding(.horizontal)
        .padding(.top, 4)
        .padding(.bottom, 8)
    }

    private func tabButton(_ label: String, icon: String, tag: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.25)) { selectedTab = tag }
        } label: {
            VStack(spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: icon)
                        .font(.caption)
                    Text(label)
                        .font(.subheadline.bold())
                }
                .foregroundStyle(selectedTab == tag ? .primary : .secondary)
                .frame(maxWidth: .infinity)

                Rectangle()
                    .fill(selectedTab == tag ? Color.accentColor : Color.clear)
                    .frame(height: 2)
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Parts Tab

private struct PartsTab: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Part.createdAt) private var parts: [Part]
    @Query private var connections: [PartConnection]

    @State private var filterRole: PartRole?
    @State private var sortOption: PartSortOption = .newest
    @State private var showEditor = false
    @State private var editingPart: Part?
    @State private var partToDelete: Part?
    @State private var showDeleteConfirmation = false

    private var filteredParts: [Part] {
        var result = parts
        if let role = filterRole {
            result = result.filter { $0.role == role }
        }
        switch sortOption {
        case .name: result.sort { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .role: result.sort { $0.roleRaw < $1.roleRaw }
        case .percentage: result.sort { $0.percentage > $1.percentage }
        case .newest: result.sort { $0.createdAt > $1.createdAt }
        case .oldest: result.sort { $0.createdAt < $1.createdAt }
        }
        return result
    }

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Filter & Sort bar
                filterSortBar
                    .padding(.top, 8)

                // Role Filter
                roleFilter

                // Parts Grid
                if filteredParts.isEmpty {
                    ContentUnavailableView(
                        "No Parts Yet",
                        systemImage: "person.3",
                        description: Text("Tap + to begin mapping your internal system.")
                    )
                    .padding(.top, 40)
                } else {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(filteredParts) { part in
                            NavigationLink {
                                PartDetailView(part: part, allParts: parts)
                            } label: {
                                PartCard(part: part, connectionCount: connectionCount(for: part))
                            }
                            .contextMenu {
                                Button {
                                    editingPart = part
                                    showEditor = true
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    partToDelete = part
                                    showDeleteConfirmation = true
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                let part = Part()
                modelContext.insert(part)
                editingPart = part
                showEditor = true
            } label: {
                Image(systemName: "plus")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.accentColor, in: Circle())
                    .shadow(radius: 4, y: 2)
            }
            .padding(.trailing, 20)
            .padding(.bottom, 20)
        }
        .sheet(isPresented: $showEditor) {
            if let part = editingPart {
                PartEditorSheet(part: part)
            }
        }
        .alert("Delete Part", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) { partToDelete = nil }
            Button("Delete", role: .destructive) {
                if let part = partToDelete {
                    deletePart(part)
                    partToDelete = nil
                }
            }
        } message: {
            Text("Are you sure you want to delete \"\(partToDelete?.name ?? "")\"? This will also remove its connections and cannot be undone.")
        }
    }

    private func deletePart(_ part: Part) {
        for conn in connections where conn.fromPartID == part.id || conn.toPartID == part.id {
            modelContext.delete(conn)
        }
        modelContext.delete(part)
    }

    // MARK: - Filter & Sort Bar

    private var filterSortBar: some View {
        HStack {
            Text("\(filteredParts.count) Members")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Menu {
                ForEach(PartSortOption.allCases, id: \.self) { option in
                    Button {
                        sortOption = option
                    } label: {
                        HStack {
                            Text(option.rawValue)
                            if sortOption == option {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.arrow.down")
                    Text(sortOption.rawValue)
                }
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.secondary.opacity(0.1), in: Capsule())
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Role Filter

    private var roleFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(label: "All", role: nil, count: parts.count)
                ForEach(PartRole.allCases, id: \.self) { role in
                    filterChip(label: role.rawValue, role: role, count: parts.filter { $0.role == role }.count)
                }
            }
            .padding(.horizontal)
        }
    }

    private func filterChip(label: String, role: PartRole?, count: Int) -> some View {
        let isActive = filterRole == role
        return Button {
            withAnimation { filterRole = role }
        } label: {
            HStack(spacing: 4) {
                if let role {
                    Image(systemName: role.icon)
                        .font(.caption)
                }
                Text(label)
                    .font(.caption.bold())
                Text("(\(count))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isActive ? (role?.color ?? Color.primary).opacity(0.15) : Color.secondary.opacity(0.08), in: Capsule())
            .foregroundStyle(isActive ? (role?.color ?? Color.primary) : .secondary)
        }
    }

    private func connectionCount(for part: Part) -> Int {
        connections.filter { $0.fromPartID == part.id || $0.toPartID == part.id }.count
    }
}

// MARK: - Links Tab

private struct LinksTab: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var connections: [PartConnection]
    @Query(sort: \Part.createdAt) private var parts: [Part]

    @State private var editingConnection: PartConnection?
    @State private var filterType: RelationshipType?
    @State private var sortOption: LinkSortOption = .newest
    @State private var showNewLinkFromPicker = false
    @State private var newLinkFromPart: Part?
    @State private var showNewLinkToPicker = false

    private var filteredConnections: [PartConnection] {
        var result = Array(connections)
        if let type = filterType {
            result = result.filter { $0.relationship == type }
        }
        switch sortOption {
        case .relationship: result.sort { $0.relationshipRaw < $1.relationshipRaw }
        case .strength: result.sort { $0.strength > $1.strength }
        case .newest: break // SwiftData default
        }
        return result
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Filter & Sort
                linkFilterSortBar
                    .padding(.top, 8)

                // Type filter chips
                typeFilter

                if filteredConnections.isEmpty {
                    ContentUnavailableView(
                        "No Links",
                        systemImage: "link",
                        description: Text("Link parts together on the Map tab to see their relationships here.")
                    )
                    .padding(.top, 60)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredConnections) { connection in
                            connectionRow(connection)
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .sheet(item: $editingConnection) { conn in
            ConnectionEditorSheet(connection: conn, parts: parts)
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                showNewLinkFromPicker = true
            } label: {
                Image(systemName: "plus")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.accentColor, in: Circle())
                    .shadow(radius: 4, y: 2)
            }
            .padding(.trailing, 20)
            .padding(.bottom, 20)
        }
        .sheet(isPresented: $showNewLinkFromPicker) {
            NavigationStack {
                List(parts) { part in
                    Button {
                        newLinkFromPart = part
                        showNewLinkFromPicker = false
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                            showNewLinkToPicker = true
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text(part.emoji)
                            Text(part.name)
                                .font(.body.bold())
                        }
                    }
                }
                .navigationTitle("Link From…")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showNewLinkFromPicker = false }
                    }
                }
            }
        }
        .sheet(isPresented: $showNewLinkToPicker) {
            NavigationStack {
                List(parts.filter { $0.id != newLinkFromPart?.id }) { part in
                    Button {
                        if let from = newLinkFromPart {
                            let alreadyExists = connections.contains { c in
                                c.fromPartID == from.id && c.toPartID == part.id
                            }
                            if !alreadyExists {
                                let conn = PartConnection(fromPartID: from.id, toPartID: part.id)
                                modelContext.insert(conn)
                                let newConn = conn
                                showNewLinkToPicker = false
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                                    editingConnection = newConn
                                }
                            } else {
                                showNewLinkToPicker = false
                            }
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Text(part.emoji)
                            Text(part.name)
                                .font(.body.bold())
                        }
                    }
                }
                .navigationTitle("Link To…")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showNewLinkToPicker = false }
                    }
                }
            }
        }
    }

    private var linkFilterSortBar: some View {
        HStack {
            Text("\(filteredConnections.count) Links")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
            Menu {
                ForEach(LinkSortOption.allCases, id: \.self) { option in
                    Button {
                        sortOption = option
                    } label: {
                        HStack {
                            Text(option.rawValue)
                            if sortOption == option {
                                Image(systemName: "checkmark")
                            }
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up.arrow.down")
                    Text(sortOption.rawValue)
                }
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.secondary.opacity(0.1), in: Capsule())
            }
        }
        .padding(.horizontal)
    }

    private var typeFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Button {
                    withAnimation { filterType = nil }
                } label: {
                    Text("All")
                        .font(.caption.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 7)
                        .background(filterType == nil ? Color.primary.opacity(0.15) : Color.secondary.opacity(0.08), in: Capsule())
                        .foregroundStyle(filterType == nil ? .primary : .secondary)
                }

                ForEach(RelationshipType.allCases, id: \.self) { type in
                    Button {
                        withAnimation { filterType = type }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: type.icon)
                                .font(.caption)
                            Text(type.rawValue)
                                .font(.caption.bold())
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(filterType == type ? type.color.opacity(0.15) : Color.secondary.opacity(0.08), in: Capsule())
                        .foregroundStyle(filterType == type ? type.color : .secondary)
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private func connectionRow(_ connection: PartConnection) -> some View {
        let fromPart = parts.first(where: { $0.id == connection.fromPartID })
        let toPart = parts.first(where: { $0.id == connection.toPartID })

        return Button {
            editingConnection = connection
        } label: {
            VStack(spacing: 10) {
                HStack {
                    if let from = fromPart {
                        partPill(from)
                    }
                    Image(systemName: "arrow.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let to = toPart {
                        partPill(to)
                    }
                    Spacer()
                }

                HStack(spacing: 6) {
                    Image(systemName: connection.relationship.icon)
                        .font(.caption)
                        .foregroundStyle(connection.relationship.color)
                    Text(connection.relationship.rawValue)
                        .font(.subheadline.bold())
                        .foregroundStyle(connection.relationship.color)
                    Spacer()
                    strengthDots(connection.strength)
                }

                if !connection.notes.isEmpty {
                    Text(connection.notes)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(14)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                modelContext.delete(connection)
            } label: {
                Label("Delete Link", systemImage: "trash")
            }
        }
    }

    private func partPill(_ part: Part) -> some View {
        HStack(spacing: 4) {
            Text(part.emoji)
                .font(.caption)
            Text(part.name)
                .font(.caption.bold())
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(part.displayColor.opacity(0.12), in: Capsule())
        .foregroundStyle(part.displayColor)
    }

    private func strengthDots(_ strength: Double) -> some View {
        HStack(spacing: 3) {
            ForEach(0..<5) { i in
                Circle()
                    .fill(Double(i) / 5.0 < strength ? Color.primary : Color.secondary.opacity(0.2))
                    .frame(width: 6, height: 6)
            }
        }
    }
}

// MARK: - Part Card

struct PartCard: View {
    let part: Part
    let connectionCount: Int

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(part.displayColor.opacity(0.12))
                    .frame(width: 64, height: 64)

                if let imageData = part.imageData, let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(Circle())
                } else {
                    Text(part.emoji)
                        .font(.system(size: 28))
                }

                Circle()
                    .trim(from: 0, to: part.percentage / 100)
                    .stroke(part.displayColor, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 70, height: 70)
                    .rotationEffect(.degrees(-90))
            }

            Text(part.name)
                .font(.subheadline.bold())
                .lineLimit(1)

            HStack(spacing: 8) {
                Label("\(Int(part.percentage))%", systemImage: "chart.pie")
                    .font(.caption2)
                if connectionCount > 0 {
                    Label("\(connectionCount)", systemImage: "link")
                        .font(.caption2)
                }
            }
            .foregroundStyle(.secondary)

            HStack(spacing: 2) {
                Image(systemName: part.role.icon)
                    .font(.system(size: 8))
                Text(part.role.rawValue)
                    .font(.system(size: 10))
            }
            .foregroundStyle(part.displayColor)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(part.displayColor.opacity(0.1), in: Capsule())
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
    }
}
