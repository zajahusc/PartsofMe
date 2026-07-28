import SwiftUI
import SwiftData

// MARK: - Canvas Mode

enum CanvasMode: Equatable {
    case select
    case connect(fromPartID: UUID?)
    case add
}

// MARK: - Canvas View Model

@MainActor
class CanvasViewModel: ObservableObject {

    // MARK: Canvas State
    @Published var canvasScale: CGFloat = 1.0
    @Published var canvasOffset: CGSize = .zero
    @Published var selectedPartID: UUID?
    @Published var mode: CanvasMode = .select
    @Published var showPartEditor: Bool = false
    @Published var editingPart: Part?
    @Published var showConnectionEditor: Bool = false
    @Published var editingConnection: PartConnection?
    @Published var pendingConnectionFrom: UUID?

    // MARK: Drag State — no longer needed, using @GestureState in view

    // Canvas coordinate system: (0,0) is center of screen at default offset

    // MARK: - Part Actions

    func addPart(at location: CGPoint, in context: ModelContext) {
        // Convert screen point to canvas coordinates
        let canvasPoint = screenToCanvas(location)
        let part = Part(
            positionX: canvasPoint.x,
            positionY: canvasPoint.y
        )
        context.insert(part)
        selectedPartID = part.id
        editingPart = part
        showPartEditor = true
    }

    func movePart(_ part: Part, to location: CGPoint) {
        part.positionX = location.x
        part.positionY = location.y
        part.updatedAt = Date()
    }

    func deletePart(_ part: Part, connections: [PartConnection], in context: ModelContext) {
        // Remove all connections involving this part
        for conn in connections where conn.fromPartID == part.id || conn.toPartID == part.id {
            context.delete(conn)
        }
        context.delete(part)
        if selectedPartID == part.id {
            selectedPartID = nil
        }
    }

    // MARK: - Connection Actions

    func startConnection(from partID: UUID) {
        mode = .connect(fromPartID: partID)
        pendingConnectionFrom = partID
    }

    func completeConnection(to partID: UUID, existingConnections: [PartConnection], in context: ModelContext) {
        guard let fromID = pendingConnectionFrom, fromID != partID else {
            cancelConnection()
            return
        }

        // Check for duplicate in same direction only (allow A→B and B→A)
        let exists = existingConnections.contains { conn in
            conn.fromPartID == fromID && conn.toPartID == partID
        }

        if !exists {
            let connection = PartConnection(fromPartID: fromID, toPartID: partID)
            context.insert(connection)
            editingConnection = connection
            showConnectionEditor = true
        }

        cancelConnection()
    }

    func cancelConnection() {
        mode = .select
        pendingConnectionFrom = nil
    }

    func deleteConnection(_ connection: PartConnection, in context: ModelContext) {
        context.delete(connection)
    }

    // MARK: - Coordinate Translation

    func screenToCanvas(_ point: CGPoint) -> CGPoint {
        CGPoint(
            x: (point.x - canvasOffset.width) / canvasScale,
            y: (point.y - canvasOffset.height) / canvasScale
        )
    }

    func canvasToScreen(_ point: CGPoint) -> CGPoint {
        CGPoint(
            x: point.x * canvasScale + canvasOffset.width,
            y: point.y * canvasScale + canvasOffset.height
        )
    }

    // MARK: - Zoom

    func zoom(by factor: CGFloat, anchor: CGPoint) {
        let newScale = max(0.3, min(3.0, canvasScale * factor))
        let ratio = newScale / canvasScale

        canvasOffset = CGSize(
            width: anchor.x - (anchor.x - canvasOffset.width) * ratio,
            height: anchor.y - (anchor.y - canvasOffset.height) * ratio
        )
        canvasScale = newScale
    }

    func resetView() {
        withAnimation(.spring(response: 0.4)) {
            canvasScale = 1.0
            canvasOffset = .zero
        }
    }

    // MARK: - Selection

    func selectPart(_ part: Part) {
        if case .connect = mode {
            // In connect mode, tapping a part completes the connection
            return
        }
        selectedPartID = part.id
    }

    func deselectAll() {
        selectedPartID = nil
        if case .connect = mode {
            cancelConnection()
        }
    }

    // MARK: - Helpers

    func partPosition(_ part: Part) -> CGPoint {
        CGPoint(x: part.positionX, y: part.positionY)
    }

    func connectionMidpoint(from: Part, to: Part) -> CGPoint {
        CGPoint(
            x: (from.positionX + to.positionX) / 2,
            y: (from.positionY + to.positionY) / 2
        )
    }
}
