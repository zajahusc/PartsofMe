import SwiftUI
import SwiftData

// MARK: - Territory Map View
// A treemap-style visualization where each part is shown as a colored territory
// sized proportionally to its presence percentage — like states on a political map.

struct TerritoryMapView: View {
    @Query(sort: \Part.createdAt) private var parts: [Part]
    @Query private var connections: [PartConnection]

    var body: some View {
        GeometryReader { geo in
            if parts.isEmpty {
                ContentUnavailableView(
                    "No Parts Yet",
                    systemImage: "map",
                    description: Text("Add parts to see your system as a territory map.")
                )
            } else {
                let sorted = sortedParts
                let rects = computeTreemap(items: sorted, in: CGRect(origin: .zero, size: geo.size))
                let centers = buildCenterMap(parts: sorted, rects: rects)

                ZStack(alignment: .topLeading) {
                    // Territory cells
                    ForEach(Array(zip(sorted, rects)), id: \.0.id) { part, rect in
                        TerritoryCell(part: part, rect: rect)
                    }

                    // Connection arcs overlaid
                    ForEach(connections) { conn in
                        if let from = centers[conn.fromPartID],
                           let to = centers[conn.toPartID] {
                            TerritoryConnectionArc(
                                from: from,
                                to: to,
                                color: conn.relationship.color,
                                strength: conn.strength
                            )
                        }
                    }
                }
            }
        }
    }

    private func buildCenterMap(parts: [Part], rects: [CGRect]) -> [UUID: CGPoint] {
        var map = [UUID: CGPoint]()
        for (part, rect) in zip(parts, rects) {
            map[part.id] = CGPoint(x: rect.midX, y: rect.midY)
        }
        return map
    }

    // Sort largest first for better treemap layout
    private var sortedParts: [Part] {
        parts.sorted { $0.percentage > $1.percentage }
    }

    // MARK: - Squarified Treemap Algorithm

    private func computeTreemap(items: [Part], in bounds: CGRect) -> [CGRect] {
        guard !items.isEmpty else { return [] }

        let total = items.reduce(0.0) { $0 + max($1.percentage, 1) }
        let areas = items.map { max($0.percentage, 1) / total * Double(bounds.width * bounds.height) }

        var rects = [CGRect](repeating: .zero, count: items.count)
        layoutStrip(indices: Array(0..<items.count), areas: areas, in: bounds, rects: &rects)
        return rects
    }

    private func layoutStrip(indices: [Int], areas: [Double], in bounds: CGRect, rects: inout [CGRect]) {
        guard !indices.isEmpty else { return }
        if indices.count == 1 {
            rects[indices[0]] = bounds
            return
        }

        let totalArea = indices.reduce(0.0) { $0 + areas[$1] }
        let isWide = bounds.width >= bounds.height

        // Find the best split point using squarified heuristic
        var bestSplit = 1
        var bestWorst = CGFloat.infinity

        var runningArea = 0.0
        for i in 0..<(indices.count - 1) {
            runningArea += areas[indices[i]]
            let fraction = CGFloat(runningArea / totalArea)

            let stripSize = isWide ? bounds.width * fraction : bounds.height * fraction
            guard stripSize > 0 else { continue }

            // Check worst aspect ratio in this strip
            var worst: CGFloat = 0
            var stripRunning = 0.0
            for j in 0...i {
                stripRunning += areas[indices[j]]
                let itemFraction = CGFloat(areas[indices[j]] / runningArea)
                let itemLen = isWide ? bounds.height * itemFraction : bounds.width * itemFraction
                let ratio = max(stripSize / max(itemLen, 0.1), max(itemLen, 0.1) / max(stripSize, 0.1))
                worst = max(worst, ratio)
            }

            if worst < bestWorst {
                bestWorst = worst
                bestSplit = i + 1
            }
        }

        // Layout the first strip
        let stripIndices = Array(indices.prefix(bestSplit))
        let remainingIndices = Array(indices.dropFirst(bestSplit))
        let stripArea = stripIndices.reduce(0.0) { $0 + areas[$1] }
        let fraction = CGFloat(stripArea / totalArea)

        var stripBounds: CGRect
        var remainBounds: CGRect

        if isWide {
            let w = bounds.width * fraction
            stripBounds = CGRect(x: bounds.minX, y: bounds.minY, width: w, height: bounds.height)
            remainBounds = CGRect(x: bounds.minX + w, y: bounds.minY, width: bounds.width - w, height: bounds.height)
        } else {
            let h = bounds.height * fraction
            stripBounds = CGRect(x: bounds.minX, y: bounds.minY, width: bounds.width, height: h)
            remainBounds = CGRect(x: bounds.minX, y: bounds.minY + h, width: bounds.width, height: bounds.height - h)
        }

        // Fill the strip
        var offset: CGFloat = 0
        for idx in stripIndices {
            let itemFraction = CGFloat(areas[idx] / stripArea)
            let rect: CGRect
            if isWide {
                let h = stripBounds.height * itemFraction
                rect = CGRect(x: stripBounds.minX, y: stripBounds.minY + offset, width: stripBounds.width, height: h)
                offset += h
            } else {
                let w = stripBounds.width * itemFraction
                rect = CGRect(x: stripBounds.minX + offset, y: stripBounds.minY, width: w, height: stripBounds.height)
                offset += w
            }
            rects[idx] = rect
        }

        // Recurse for remaining
        if !remainingIndices.isEmpty {
            layoutStrip(indices: remainingIndices, areas: areas, in: remainBounds, rects: &rects)
        }
    }
}

// MARK: - Territory Cell

private struct TerritoryCell: View {
    let part: Part
    let rect: CGRect

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 6)
                .fill(part.displayColor.opacity(0.25))
            RoundedRectangle(cornerRadius: 6)
                .stroke(part.displayColor, lineWidth: 2)

            VStack(spacing: 4) {
                if rect.height > 60 && rect.width > 50 {
                    if let imageData = part.imageData, let uiImage = UIImage(data: imageData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: min(rect.width * 0.4, 44), height: min(rect.width * 0.4, 44))
                            .clipShape(Circle())
                    } else {
                        Text(part.emoji)
                            .font(.system(size: min(rect.width * 0.25, 36)))
                    }
                }

                if rect.width > 40 {
                    Text(part.name)
                        .font(.system(size: min(rect.width * 0.1, 14), weight: .bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }

                if rect.height > 50 && rect.width > 40 {
                    Text("\(Int(part.percentage))%")
                        .font(.system(size: min(rect.width * 0.08, 12), weight: .semibold))
                        .foregroundStyle(part.displayColor)
                }

                if rect.height > 80 && rect.width > 60 {
                    HStack(spacing: 2) {
                        Image(systemName: part.role.icon)
                            .font(.system(size: 8))
                        Text(part.role.rawValue)
                            .font(.system(size: 9))
                    }
                    .foregroundStyle(.secondary)
                }
            }
            .padding(6)
        }
        .frame(width: rect.width, height: rect.height)
        .offset(x: rect.minX, y: rect.minY)
    }
}

// MARK: - Territory Connection Arc
// Draws a curved arc between two territory cell centers to represent a connection.

private struct TerritoryConnectionArc: View {
    let from: CGPoint
    let to: CGPoint
    let color: Color
    let strength: Double

    var body: some View {
        let lineWidth = 1.0 + strength * 2.5
        let dx = to.x - from.x
        let dy = to.y - from.y
        let dist = sqrt(dx * dx + dy * dy)
        // Control point offset perpendicular to the line — creates a visible arc
        let curvature = max(dist * 0.25, 20)
        let midX = (from.x + to.x) / 2
        let midY = (from.y + to.y) / 2
        // Perpendicular direction (rotate 90°)
        let nx = dist > 0 ? -dy / dist : 0
        let ny = dist > 0 ? dx / dist : 0
        let cp = CGPoint(x: midX + nx * curvature, y: midY + ny * curvature)

        Path { path in
            path.move(to: from)
            path.addQuadCurve(to: to, control: cp)
        }
        .stroke(color.opacity(0.5), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        .allowsHitTesting(false)
    }
}
