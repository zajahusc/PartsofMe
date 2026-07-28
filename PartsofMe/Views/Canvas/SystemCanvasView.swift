import SwiftUI
import SwiftData

// MARK: - System Canvas View
// The main interactive diagram where parts are laid out, dragged, and connected.

struct SystemCanvasView: View {
    @Environment(\.modelContext) private var modelContext
    @StateObject private var vm = CanvasViewModel()
    @Query(sort: \Part.createdAt) private var parts: [Part]
    @Query private var connections: [PartConnection]

    // Gesture state for two-finger pan
    @GestureState private var panOffset: CGSize = .zero
    // Gesture state for pinch zoom
    @GestureState private var zoomScale: CGFloat = 1.0
    // Actual visible canvas area (from GeometryReader)
    @State private var canvasSize: CGSize = .zero
    @State private var showTerritoryView = false

    var body: some View {
        NavigationStack {
            if showTerritoryView {
                territoryContent
            } else {
                graphContent
            }
        }
    }

    // MARK: - Territory View

    private var territoryContent: some View {
        TerritoryMapView()
            .navigationTitle("Map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            showTerritoryView.toggle()
                        }
                    } label: {
                        Image(systemName: "circle.grid.cross.fill")
                    }
                    .accessibilityLabel("Switch to Graph View")
                }
            }
    }

    // MARK: - Graph View

    private var graphContent: some View {
        GeometryReader { geo in
                let currentOffset = CGSize(
                    width: vm.canvasOffset.width + panOffset.width,
                    height: vm.canvasOffset.height + panOffset.height
                )
                let currentScale = vm.canvasScale * zoomScale

                ZStack {
                    // Background
                    Color(UIColor.systemGroupedBackground)
                        .ignoresSafeArea()

                    // Canvas content (transformed)
                    canvasContent
                        .scaleEffect(currentScale, anchor: .topLeading)
                        .offset(currentOffset)

                    // Empty state
                    if parts.isEmpty {
                        emptyState
                    }

                    // Connecting banner at bottom
                    if vm.pendingConnectionFrom != nil {
                        VStack {
                            Spacer()
                            connectingBanner
                        }
                    }
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    vm.deselectAll()
                }
                .gesture(twoFingerPan)
                .gesture(pinchZoom)
                .onAppear { canvasSize = geo.size }
                .onChange(of: geo.size) { _, newSize in canvasSize = newSize }
            }
            .navigationTitle("Map")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            showTerritoryView.toggle()
                        }
                    } label: {
                        Image(systemName: "square.grid.2x2")
                    }
                    .accessibilityLabel("Switch to Territory View")
                }
                ToolbarItemGroup(placement: .primaryAction) {
                    Button { zoomToFitAll() } label: {
                        Image(systemName: "scope")
                    }
                    .accessibilityLabel("Fit to View")

                    Menu {
                        Button { addPartAtCenter() } label: {
                            Label("Add Part", systemImage: "plus.circle")
                        }

                        if vm.pendingConnectionFrom != nil {
                            Button { vm.cancelConnection() } label: {
                                Label("Cancel Link", systemImage: "xmark.circle")
                            }
                        } else {
                            Button {
                                if let selected = vm.selectedPartID {
                                    vm.startConnection(from: selected)
                                }
                            } label: {
                                Label("Link Parts", systemImage: "link")
                            }
                            .disabled(vm.selectedPartID == nil)
                        }
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Color.accentColor)
                    }
                }
            }
            .sheet(isPresented: $vm.showPartEditor) {
                if let part = vm.editingPart {
                    PartEditorSheet(part: part)
                }
            }
            .sheet(isPresented: $vm.showConnectionEditor) {
                if let conn = vm.editingConnection {
                    ConnectionEditorSheet(connection: conn, parts: parts)
                }
            }
    }

    // MARK: - Canvas Content

    private var canvasContent: some View {
        ZStack {
            // Grid dots for spatial reference
            CanvasGridView()
                .frame(width: 2000, height: 2000)
                .offset(x: -1000, y: -1000)
                .allowsHitTesting(false)

            // Connection lines (drawn behind nodes)
            ForEach(connections) { connection in
                ConnectionLineView(
                    connection: connection,
                    parts: parts,
                    allConnections: connections,
                    isSelected: false,
                    onTap: {
                        vm.editingConnection = connection
                        vm.showConnectionEditor = true
                    }
                )
            }

            // Part nodes
            ForEach(parts) { part in
                PartNodeView(
                    part: part,
                    isSelected: vm.selectedPartID == part.id,
                    isConnecting: vm.pendingConnectionFrom != nil,
                    onTap: {
                        if vm.pendingConnectionFrom != nil {
                            vm.completeConnection(to: part.id, existingConnections: connections, in: modelContext)
                        } else {
                            vm.selectPart(part)
                        }
                    },
                    onDoubleTap: {
                        vm.editingPart = part
                        vm.showPartEditor = true
                    },
                    onConnect: {
                        vm.startConnection(from: part.id)
                    },
                    onDelete: {
                        vm.deletePart(part, connections: connections, in: modelContext)
                    }
                )
                .position(x: part.positionX, y: part.positionY)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            vm.movePart(part, to: CGPoint(
                                x: value.location.x,
                                y: value.location.y
                            ))
                        }
                )
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "circle.grid.cross.fill")
                .font(.system(size: 56))
                .foregroundStyle(.secondary.opacity(0.4))

            Text("Your Internal System")
                .font(.title2.bold())

            Text("Tap **+** in the toolbar to create your first part.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button {
                addPartAtCenter()
            } label: {
                Label("Add First Part", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.accentColor, in: Capsule())
                    .foregroundStyle(.white)
            }
            .padding(.top, 8)
        }
        .padding()
    }

    // MARK: - Connecting Banner

    private var connectingBanner: some View {
        HStack {
            Image(systemName: "link")
            Text("Tap another part to connect")
            Spacer()
            Button("Cancel") { vm.cancelConnection() }
                .buttonStyle(.bordered)
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding()
    }

    // MARK: - Gestures

    private var twoFingerPan: some Gesture {
        DragGesture(minimumDistance: 5)
            .updating($panOffset) { value, state, _ in
                state = value.translation
            }
            .onEnded { value in
                vm.canvasOffset = CGSize(
                    width: vm.canvasOffset.width + value.translation.width,
                    height: vm.canvasOffset.height + value.translation.height
                )
            }
    }

    private var pinchZoom: some Gesture {
        MagnificationGesture()
            .updating($zoomScale) { value, state, _ in
                state = value
            }
            .onEnded { value in
                let newScale = max(0.3, min(3.0, vm.canvasScale * value))
                vm.canvasScale = newScale
            }
    }

    // MARK: - Helpers

    private func addPartAtCenter() {
        let screenCenter = CGPoint(
            x: UIScreen.main.bounds.midX,
            y: UIScreen.main.bounds.midY
        )
        let canvasPoint = vm.screenToCanvas(screenCenter)
        let jitter = Double.random(in: -60...60)
        let part = Part(
            positionX: canvasPoint.x + jitter,
            positionY: canvasPoint.y + jitter
        )
        modelContext.insert(part)
        vm.editingPart = part
        vm.showPartEditor = true
    }

    private func zoomToFitAll() {
        guard !parts.isEmpty else {
            vm.resetView()
            return
        }

        let padding: CGFloat = 60

        // Bounding box of all parts
        let minX = parts.map(\.positionX).min()!
        let maxX = parts.map(\.positionX).max()!
        let minY = parts.map(\.positionY).min()!
        let maxY = parts.map(\.positionY).max()!

        let contentWidth = maxX - minX
        let contentHeight = maxY - minY
        let contentCenterX = (minX + maxX) / 2
        let contentCenterY = (minY + maxY) / 2

        // Use actual visible canvas size (from GeometryReader)
        let availableWidth = canvasSize.width - padding * 2
        let availableHeight = canvasSize.height - padding * 2

        var newScale: CGFloat = 1.0
        if contentWidth > 0 && contentHeight > 0 {
            newScale = min(availableWidth / contentWidth, availableHeight / contentHeight)
        } else if contentWidth > 0 {
            newScale = availableWidth / contentWidth
        } else if contentHeight > 0 {
            newScale = availableHeight / contentHeight
        }
        newScale = max(0.3, min(3.0, newScale))

        // With .scaleEffect(anchor: .topLeading), screen position of a
        // canvas point (cx, cy) is: (cx * scale + offsetX, cy * scale + offsetY)
        // To center contentCenter in the visible area:
        //   viewCenter = contentCenter * scale + offset
        //   offset = viewCenter - contentCenter * scale
        let viewCenterX = canvasSize.width / 2
        let viewCenterY = canvasSize.height / 2

        withAnimation(.spring(response: 0.4)) {
            vm.canvasScale = newScale
            vm.canvasOffset = CGSize(
                width: viewCenterX - contentCenterX * newScale,
                height: viewCenterY - contentCenterY * newScale
            )
        }
    }
}

// MARK: - Canvas Grid

struct CanvasGridView: View {
    let spacing: CGFloat = 50
    let dotSize: CGFloat = 2

    var body: some View {
        Canvas { context, size in
            let rows = Int(size.height / spacing)
            let cols = Int(size.width / spacing)

            for row in 0...rows {
                for col in 0...cols {
                    let point = CGPoint(x: CGFloat(col) * spacing, y: CGFloat(row) * spacing)
                    let rect = CGRect(x: point.x - dotSize/2, y: point.y - dotSize/2, width: dotSize, height: dotSize)
                    context.fill(Path(ellipseIn: rect), with: .color(.secondary.opacity(0.2)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}
