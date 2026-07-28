import SwiftUI
import SwiftData
import PhotosUI

// MARK: - Part Editor Sheet
// Full editor for creating/modifying a part's profile.
// Organized by IFS-informed sections: identity, emotions, body, relationships.

struct PartEditorSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var part: Part

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var emojiText = ""
    @State private var showDeleteConfirmation = false
    @FocusState private var emojiFieldFocused: Bool

    var body: some View {
        NavigationStack {
            Form {
                // MARK: Identity Section
                // MARK: Identity
                Section {
                    HStack {
                        PhotosPicker(selection: $selectedPhoto, matching: .images) {
                            ZStack {
                                Circle()
                                    .fill(part.displayColor.opacity(0.1))
                                    .frame(width: 60, height: 60)

                                if let imageData = part.imageData, let uiImage = UIImage(data: imageData) {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 54, height: 54)
                                        .clipShape(Circle())
                                } else {
                                    Text(part.emoji)
                                        .font(.system(size: 32))
                                }

                                // Camera badge
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 10))
                                    .foregroundStyle(.white)
                                    .padding(4)
                                    .background(Color.accentColor, in: Circle())
                                    .offset(x: 20, y: 20)
                            }
                        }
                        .buttonStyle(.plain)
                        .onChange(of: selectedPhoto) { _, newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                                    part.imageData = data
                                }
                            }
                        }
                        .contextMenu {
                            if part.imageData != nil {
                                Button("Remove Photo", role: .destructive) {
                                    part.imageData = nil
                                    selectedPhoto = nil
                                }
                            }
                        }

                        TextField("Part Name", text: $part.name)
                            .font(.title3.bold())
                    }
                    .padding(.vertical, 4)

                    Picker("Role", selection: $part.role) {
                        ForEach(PartRole.allCases, id: \.self) { role in
                            HStack {
                                Image(systemName: role.icon)
                                Text(role.rawValue)
                            }
                            .tag(role)
                        }
                    }
                    .pickerStyle(.menu)

                    // Emoji — tapping opens the emoji keyboard directly
                    HStack {
                        Image(systemName: "face.smiling")
                        Text("Emoji")
                        Spacer()
                        Text(part.emoji)
                            .font(.title2)
                        // Hidden text field to trigger emoji keyboard
                        TextField("", text: $emojiText)
                            .textInputAutocapitalization(.never)
                            .focused($emojiFieldFocused)
                            .frame(width: 1, height: 1)
                            .opacity(0.01)
                            .onChange(of: emojiText) { _, newValue in
                                if let first = newValue.first, first.isEmoji {
                                    part.emoji = String(first)
                                }
                                emojiText = ""
                                emojiFieldFocused = false
                            }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture { emojiFieldFocused = true }
                } header: {
                    Text("Identity")
                } footer: {
                    Text(part.role.description)
                        .font(.caption)
                }

                // MARK: Presence
                Section("Presence") {
                    VStack(alignment: .leading) {
                        HStack {
                            Text("How much of me right now")
                            Spacer()
                            Text("\(Int(part.percentage))%")
                                .fontWeight(.semibold)
                                .foregroundStyle(part.displayColor)
                        }
                        Slider(value: $part.percentage, in: 0...100, step: 1)
                            .tint(part.displayColor)
                    }

                    TextField("Perceived age (e.g. \"5\", \"teenager\")", text: $part.age)

                    TextField("Where in your body", text: $part.bodyLocation)

                    Toggle("Currently active", isOn: $part.isActive)
                }

                // MARK: Inner World
                Section("Inner World") {
                    VStack(alignment: .leading) {
                        Text("Core Emotions")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        TextField("e.g. fear, sadness, anger", text: $part.emotions)
                    }

                    VStack(alignment: .leading) {
                        Text("Triggers")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        TextField("What activates this part?", text: $part.triggers, axis: .vertical)
                            .lineLimit(2...4)
                    }

                    VStack(alignment: .leading) {
                        Text("Needs")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        TextField("What does this part need?", text: $part.needs, axis: .vertical)
                            .lineLimit(2...4)
                    }

                    VStack(alignment: .leading) {
                        Text("Core Beliefs")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                        TextField("What does this part believe?", text: $part.beliefs, axis: .vertical)
                            .lineLimit(2...4)
                    }
                }

                // MARK: Notes
                Section("Notes & Reflections") {
                    TextEditor(text: $part.notes)
                        .frame(minHeight: 100)
                }

                // MARK: Color
                Section("Custom Color") {
                    ColorPicker("Make Unique Color", selection: customColorBinding)
                    if !part.colorHex.isEmpty {
                        Button("Reset to role color", role: .destructive) {
                            part.colorHex = ""
                        }
                    }
                }

                // MARK: Delete
                Section {
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        HStack {
                            Spacer()
                            Text("Delete Part")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle(part.name.isEmpty ? "New Part" : part.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        part.updatedAt = Date()
                        dismiss()
                    }
                }
            }
            .alert("Delete Part?", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    if let connections = try? modelContext.fetch(FetchDescriptor<PartConnection>()) {
                        for conn in connections where conn.fromPartID == part.id || conn.toPartID == part.id {
                            modelContext.delete(conn)
                        }
                    }
                    modelContext.delete(part)
                    dismiss()
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will permanently remove \"\(part.name.isEmpty ? "this part" : part.name)\" and its connections. This cannot be undone.")
            }
        }
    }

    // MARK: - Color Binding

    private var customColorBinding: Binding<Color> {
        Binding(
            get: {
                if let c = Color(hex: part.colorHex) { return c }
                return part.role.color
            },
            set: { newColor in
                part.colorHex = newColor.toHex()
            }
        )
    }
}
