import SwiftUI
import SwiftData

// MARK: - Check-In View
// Guided check-in flow: adjust each part's percentage, take a snapshot,
// and track how your internal system shifts over time.

struct CheckInView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Part.createdAt) private var parts: [Part]
    @Query(sort: \CheckInSnapshot.date, order: .reverse) private var snapshots: [CheckInSnapshot]

    @State private var isCheckingIn = false
    @State private var checkInNotes = ""
    @State private var tempPercentages: [UUID: Double] = [:]

    var body: some View {
        NavigationStack {
            Group {
                if parts.isEmpty {
                    ContentUnavailableView(
                        "No Parts to Check In With",
                        systemImage: "heart.text.clipboard",
                        description: Text("Create some parts in the System tab first, then come back to check in.")
                    )
                } else if isCheckingIn {
                    checkInFlow
                } else {
                    checkInHome
                }
            }
            .navigationTitle("Check-In")
        }
    }

    // MARK: - Check-In Home

    private var checkInHome: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Current state summary
                currentStateCard

                // Start check-in button
                Button {
                    tempPercentages = Dictionary(uniqueKeysWithValues: parts.map { ($0.id, $0.percentage) })
                    checkInNotes = ""
                    isCheckingIn = true
                } label: {
                    Label("Begin Check-In", systemImage: "heart.text.clipboard")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.accentColor, in: RoundedRectangle(cornerRadius: 16))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal)

                // History
                if !snapshots.isEmpty {
                    historySection
                }
            }
        }
    }

    // MARK: - Current State

    private var currentStateCard: some View {
        VStack(spacing: 12) {
            Text("Current System State")
                .font(.headline)

            // Donut-style bar showing all parts
            systemBar

            ForEach(parts) { part in
                HStack {
                    Text(part.emoji)
                    Text(part.name)
                        .font(.subheadline)
                    Spacer()
                    Text("\(Int(part.percentage))%")
                        .font(.subheadline.bold())
                        .foregroundStyle(part.displayColor)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal)
    }

    private var systemBar: some View {
        GeometryReader { geo in
            HStack(spacing: 2) {
                ForEach(parts) { part in
                    let fraction = max(part.percentage, 1) / max(totalPercentage, 1)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(part.displayColor)
                        .frame(width: max(4, geo.size.width * fraction))
                }
            }
        }
        .frame(height: 16)
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    private var totalPercentage: Double {
        parts.reduce(0) { $0 + $1.percentage }
    }

    // MARK: - Check-In Flow

    private var checkInFlow: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("How present is each part right now?")
                    .font(.headline)
                    .padding(.top)

                Text("Close your eyes, take a breath, and notice which parts are showing up.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                ForEach(parts) { part in
                    partSlider(part)
                }

                // Total indicator
                let total = tempPercentages.values.reduce(0, +)
                HStack {
                    Text("Total")
                        .font(.subheadline.bold())
                    Spacer()
                    Text("\(Int(total))%")
                        .font(.title3.bold())
                        .foregroundStyle(total > 100 ? .red : .green)
                }
                .padding(.horizontal)

                if total > 100 {
                    Text("Tip: Totals over 100% are valid — parts can overlap and blend. But if it feels off, adjust until it matches your felt sense.")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .padding(.horizontal)
                }

                // Notes
                VStack(alignment: .leading, spacing: 4) {
                    Text("Notes")
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                    TextField("Anything else you're noticing?", text: $checkInNotes, axis: .vertical)
                        .lineLimit(3...6)
                        .textFieldStyle(.roundedBorder)
                }
                .padding(.horizontal)

                // Save
                HStack(spacing: 16) {
                    Button("Cancel") {
                        isCheckingIn = false
                    }
                    .buttonStyle(.bordered)

                    Button {
                        saveCheckIn()
                    } label: {
                        Label("Save Check-In", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
        }
    }

    private func partSlider(_ part: Part) -> some View {
        let binding = Binding<Double>(
            get: { tempPercentages[part.id] ?? part.percentage },
            set: { tempPercentages[part.id] = $0 }
        )

        return VStack(spacing: 4) {
            HStack {
                Text(part.emoji)
                Text(part.name)
                    .font(.subheadline.bold())
                Spacer()
                Text("\(Int(binding.wrappedValue))%")
                    .font(.subheadline)
                    .foregroundStyle(part.displayColor)
                    .frame(width: 40, alignment: .trailing)
            }
            Slider(value: binding, in: 0...100, step: 1)
                .tint(part.displayColor)
        }
        .padding(.horizontal)
    }

    private func saveCheckIn() {
        // Update actual part percentages
        for part in parts {
            if let newValue = tempPercentages[part.id] {
                part.percentage = newValue
                part.updatedAt = Date()
            }
        }

        // Save snapshot
        let snapshot = CheckInSnapshot(partPercentages: tempPercentages, notes: checkInNotes)
        modelContext.insert(snapshot)

        isCheckingIn = false
    }

    // MARK: - History

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("History")
                .font(.headline)
                .padding(.horizontal)

            ForEach(snapshots.prefix(10)) { snapshot in
                snapshotRow(snapshot)
            }
        }
    }

    private func snapshotRow(_ snapshot: CheckInSnapshot) -> some View {
        let percentages = snapshot.decodedPercentages()

        return VStack(alignment: .leading, spacing: 6) {
            Text(snapshot.date, style: .date)
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            // Mini bar
            GeometryReader { geo in
                HStack(spacing: 1) {
                    ForEach(parts) { part in
                        let pct = percentages[part.id] ?? 0
                        let total = max(percentages.values.reduce(0, +), 1)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(part.displayColor)
                            .frame(width: max(2, geo.size.width * (pct / total)))
                    }
                }
            }
            .frame(height: 10)
            .clipShape(RoundedRectangle(cornerRadius: 5))

            // Labels
            HStack(spacing: 8) {
                ForEach(parts) { part in
                    if let pct = percentages[part.id], pct > 0 {
                        HStack(spacing: 2) {
                            Text(part.emoji)
                                .font(.caption2)
                            Text("\(Int(pct))%")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if !snapshot.notes.isEmpty {
                Text(snapshot.notes)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(12)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal)
    }
}
