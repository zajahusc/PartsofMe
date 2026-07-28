import SwiftUI

// MARK: - Connection Line View
// Draws a line between two connected parts with a directional label along the line.
// When `labelAbove` is true, the label sits above the line; when false, below.

struct ConnectionLineView: View {
    let connection: PartConnection
    let parts: [Part]
    var allConnections: [PartConnection] = []
    let isSelected: Bool
    var onTap: () -> Void

    private let nodeRadius: CGFloat = 45
    /// How far each line offsets from center when bidirectional
    private let lineSpacing: CGFloat = 10

    private var isBidirectional: Bool {
        allConnections.contains { c in
            c.fromPartID == connection.toPartID && c.toPartID == connection.fromPartID
        }
    }

    private var labelAbove: Bool {
        !isBidirectional || connection.fromPartID.uuidString < connection.toPartID.uuidString
    }

    var body: some View {
        if let fromPart = parts.first(where: { $0.id == connection.fromPartID }),
           let toPart = parts.first(where: { $0.id == connection.toPartID }) {
            let from = CGPoint(x: fromPart.positionX, y: fromPart.positionY)
            let to = CGPoint(x: toPart.positionX, y: toPart.positionY)
            let angle = lineAngle(from: from, to: to)
            let lineWidth = 1.5 + connection.strength * 3
            let bidir = isBidirectional
            let above = labelAbove

            // Use a canonical angle so both directions offset the same way
            // (always from smaller UUID toward larger UUID)
            let canonicalAngle: CGFloat = {
                if connection.fromPartID.uuidString < connection.toPartID.uuidString {
                    return angle
                } else {
                    return lineAngle(from: to, to: from)
                }
            }()

            // Perpendicular offset so bidirectional lines don't overlap
            let perpDir: CGFloat = above ? -1 : 1
            let lineOffset: CGFloat = bidir ? 5 * perpDir : 0
            let ox = lineOffset * CoreGraphics.cos(canonicalAngle + .pi / 2)
            let oy = lineOffset * CoreGraphics.sin(canonicalAngle + .pi / 2)
            let offFrom = CGPoint(x: from.x + ox, y: from.y + oy)
            let offTo = CGPoint(x: to.x + ox, y: to.y + oy)
            let mid = CGPoint(x: (offFrom.x + offTo.x) / 2, y: (offFrom.y + offTo.y) / 2)

            // Label sits on the outer side of each offset line
            let labelDist: CGFloat = 14.0
            let labelPerp = labelDist * perpDir

            ZStack {
                // Connection line
                connectionPath(from: offFrom, to: offTo)
                    .stroke(
                        connection.relationship.color.opacity(isSelected ? 1.0 : 0.7),
                        style: StrokeStyle(
                            lineWidth: lineWidth,
                            lineCap: .round,
                            dash: dashPattern
                        )
                    )

                // Arrowhead at destination
                arrowhead(from: offFrom, to: offTo)
                    .fill(connection.relationship.color.opacity(isSelected ? 1.0 : 0.7))

                // Label along the line
                connectionLabel(angle: angle)
                    .position(
                        x: mid.x + labelPerp * CoreGraphics.cos(canonicalAngle + .pi / 2),
                        y: mid.y + labelPerp * CoreGraphics.sin(canonicalAngle + .pi / 2)
                    )
            }
            .contentShape(connectionPath(from: offFrom, to: offTo).stroke(style: StrokeStyle(lineWidth: 20)))
            .onTapGesture { onTap() }
        }
    }

    // MARK: - Line

    private func connectionPath(from: CGPoint, to: CGPoint) -> Path {
        Path { path in
            path.move(to: from)
            path.addLine(to: to)
        }
    }

    // MARK: - Arrowhead

    private func arrowhead(from: CGPoint, to: CGPoint) -> Path {
        let dx = to.x - from.x
        let dy = to.y - from.y
        let dist = hypot(dx, dy)
        guard dist > 0 else { return Path() }

        let tip = CGPoint(
            x: to.x - (dx / dist) * nodeRadius,
            y: to.y - (dy / dist) * nodeRadius
        )
        let angle: CGFloat = atan2(dy, dx)
        let arrowLen: CGFloat = 10

        let p2 = CGPoint(
            x: tip.x - arrowLen * CoreGraphics.cos(angle - .pi / 6),
            y: tip.y - arrowLen * CoreGraphics.sin(angle - .pi / 6)
        )
        let p3 = CGPoint(
            x: tip.x - arrowLen * CoreGraphics.cos(angle + .pi / 6),
            y: tip.y - arrowLen * CoreGraphics.sin(angle + .pi / 6)
        )
        return Path { p in
            p.move(to: tip)
            p.addLine(to: p2)
            p.addLine(to: p3)
            p.closeSubpath()
        }
    }

    // MARK: - Label

    private func lineAngle(from: CGPoint, to: CGPoint) -> CGFloat {
        atan2(to.y - from.y, to.x - from.x)
    }

    private func connectionLabel(angle: CGFloat) -> some View {
        // Keep label readable (never upside-down)
        let isFlipped = angle > .pi / 2 || angle < -.pi / 2
        let displayAngle = Angle.radians(isFlipped ? angle + .pi : angle)
        let arrowIcon = isFlipped ? "arrow.left" : "arrow.right"

        return HStack(spacing: 3) {
            Image(systemName: connection.relationship.icon)
                .font(.system(size: 8))
            Text(connection.relationship.rawValue)
                .font(.system(size: 8, weight: .semibold))
            Image(systemName: arrowIcon)
                .font(.system(size: 7))
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 2)
        .background(.ultraThinMaterial, in: Capsule())
        .foregroundStyle(connection.relationship.color)
        .rotationEffect(displayAngle)
    }

    private var dashPattern: [CGFloat] {
        switch connection.relationship {
        case .conflictsWith, .polarizedWith:
            return [6, 4]
        default:
            return []
        }
    }
}
