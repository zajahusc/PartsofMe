import SwiftUI

// MARK: - Part Node View
// A draggable node on the canvas representing one part.
// Shows emoji/photo, name, role color ring, and percentage arc.

struct PartNodeView: View {
    let part: Part
    let isSelected: Bool
    let isConnecting: Bool
    var onTap: () -> Void
    var onDoubleTap: () -> Void
    var onConnect: () -> Void
    var onDelete: () -> Void

    @State private var showActions = false
    private let nodeSize: CGFloat = 80

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                // Percentage ring
                Circle()
                    .stroke(Color.secondary.opacity(0.15), lineWidth: 5)
                    .frame(width: nodeSize + 10, height: nodeSize + 10)

                Circle()
                    .trim(from: 0, to: part.percentage / 100)
                    .stroke(
                        part.displayColor,
                        style: StrokeStyle(lineWidth: 5, lineCap: .round)
                    )
                    .frame(width: nodeSize + 10, height: nodeSize + 10)
                    .rotationEffect(.degrees(-90))

                // Node body
                Circle()
                    .fill(part.displayColor.opacity(0.15))
                    .frame(width: nodeSize, height: nodeSize)
                    .overlay(
                        Circle()
                            .stroke(part.displayColor, lineWidth: isSelected ? 3 : 1.5)
                    )
                    .overlay(nodeContent)

                // Selection glow
                if isSelected {
                    Circle()
                        .stroke(part.displayColor.opacity(0.4), lineWidth: 8)
                        .frame(width: nodeSize + 16, height: nodeSize + 16)
                        .blur(radius: 4)
                }

                // Connecting pulse
                if isConnecting {
                    Circle()
                        .stroke(Color.blue.opacity(0.5), lineWidth: 2)
                        .frame(width: nodeSize + 20, height: nodeSize + 20)
                        .scaleEffect(isConnecting ? 1.2 : 1.0)
                        .opacity(isConnecting ? 0.6 : 0)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: isConnecting)
                }
            }

            // Part name
            Text(part.name)
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(1)
                .frame(maxWidth: nodeSize + 20)

            // Percentage label
            Text("\(Int(part.percentage))%")
                .font(.caption2)
                .foregroundStyle(.secondary)

            // Role badge
            HStack(spacing: 2) {
                Image(systemName: part.role.icon)
                    .font(.system(size: 8))
                Text(part.role.rawValue)
                    .font(.system(size: 9))
            }
            .foregroundStyle(part.displayColor)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(part.displayColor.opacity(0.12), in: Capsule())
        }
        .onTapGesture(count: 2) { onDoubleTap() }
        .onTapGesture { onTap() }
        .onLongPressGesture { showActions = true }
        .confirmationDialog("Part Actions", isPresented: $showActions) {
            Button("Edit") { onDoubleTap() }
            Button("Connect to...") { onConnect() }
            Button("Delete", role: .destructive) { onDelete() }
        }
    }

    @ViewBuilder
    private var nodeContent: some View {
        if let imageData = part.imageData, let uiImage = UIImage(data: imageData) {
            Image(uiImage: uiImage)
                .resizable()
                .scaledToFill()
                .frame(width: nodeSize - 8, height: nodeSize - 8)
                .clipShape(Circle())
        } else {
            Text(part.emoji)
                .font(.system(size: 32))
        }
    }
}
