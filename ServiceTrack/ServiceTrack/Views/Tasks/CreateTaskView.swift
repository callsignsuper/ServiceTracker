import SwiftUI
import SwiftData

struct CreateTaskView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Asset.name) private var allAssets: [Asset]
    @Query(sort: \Household.createdAt) private var households: [Household]

    var preselectedAsset: Asset? = nil
    /// If true, we're creating a "just did this" backdated log instead of a task.
    var backdated: Bool = false

    @State private var title: String = ""
    @State private var selectedAsset: Asset? = nil
    @State private var eta: TaskETA = .thisWeek
    @State private var assignee: HouseholdMember? = nil
    @State private var requiresPhoto: Bool = false
    @State private var showSuggestions: Bool = true

    private var members: [HouseholdMember] {
        households.first?.members ?? []
    }

    private var topAssets: [Asset] {
        allAssets.filter { $0.parent == nil }
    }

    private var suggestions: [String] {
        (selectedAsset?.type ?? .car).suggestedTaskTitles
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(backdated ? "What did you do?" : "Task title", text: $title)
                        .onChange(of: title) { _, _ in showSuggestions = title.count < 2 }

                    if showSuggestions && !suggestions.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(suggestions, id: \.self) { suggestion in
                                    Button {
                                        title = suggestion
                                        showSuggestions = false
                                        HapticService.selection()
                                    } label: {
                                        Text(suggestion)
                                            .font(.caption)
                                            .fontWeight(.medium)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(.thinMaterial, in: Capsule())
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .listRowInsets(EdgeInsets(top: 0, leading: 16, bottom: 4, trailing: 16))
                    }
                } header: {
                    Text(backdated ? "Log a service you did" : "New Task")
                }

                Section("Asset") {
                    Picker("Asset", selection: Binding(
                        get: { selectedAsset?.id },
                        set: { newId in
                            selectedAsset = allAssets.first(where: { $0.id == newId })
                        }
                    )) {
                        ForEach(topAssets) { asset in
                            HStack {
                                Image(systemName: asset.type.systemImage)
                                    .foregroundStyle(Color.forAssetType(asset.type))
                                Text(asset.name)
                            }
                            .tag(asset.id as UUID?)
                        }
                    }
                }

                if !backdated {
                    Section("When") {
                        Picker("ETA", selection: $eta) {
                            ForEach(TaskETA.allCases) { option in
                                Text(option.displayName).tag(option)
                            }
                        }
                        .pickerStyle(.segmented)
                    }

                    Section("Assign to") {
                        Picker("Assignee", selection: Binding(
                            get: { assignee?.id },
                            set: { newId in
                                if let newId { assignee = members.first(where: { $0.id == newId }) }
                                else { assignee = nil }
                            }
                        )) {
                            Text("Anyone can claim").tag(nil as UUID?)
                            ForEach(members) { member in
                                Text(member.name).tag(member.id as UUID?)
                            }
                        }
                    }

                    Section {
                        Toggle("Require photo on completion", isOn: $requiresPhoto)
                    } footer: {
                        Text("When someone marks this task done, the camera will open automatically.")
                    }
                }

                // Context briefing (auto-attached)
                if let asset = selectedAsset, !title.isEmpty {
                    if let lastCompleted = asset.tasks
                        .filter({ $0.title == title && $0.status == .completed })
                        .sorted(by: { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) })
                        .first
                    {
                        Section("Context from last time") {
                            if let brand = lastCompleted.contextLastBrand {
                                HStack {
                                    Text("Brand").foregroundStyle(.secondary)
                                    Spacer()
                                    Text(brand)
                                }
                            }
                            if let size = lastCompleted.contextLastSize {
                                HStack {
                                    Text("Size").foregroundStyle(.secondary)
                                    Spacer()
                                    Text(size)
                                }
                            }
                            if let notes = lastCompleted.completionNotes {
                                Text(notes).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .navigationTitle(backdated ? "Log Service" : "Create Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(backdated ? "Log" : "Create") { save() }
                        .fontWeight(.semibold)
                        .disabled(title.isEmpty || selectedAsset == nil)
                }
            }
            .onAppear {
                if selectedAsset == nil {
                    selectedAsset = preselectedAsset ?? topAssets.first
                }
            }
        }
    }

    private func save() {
        guard let asset = selectedAsset else { return }
        let vm = TaskViewModel(modelContext: modelContext)
        let current = households.first?.members.first(where: { $0.isCurrentUser }) ?? households.first?.members.first

        if backdated {
            // Create + immediately complete
            let task = vm.createTask(on: asset, title: title, eta: .none, assignee: current, createdBy: current)
            vm.complete(task, by: current)
        } else {
            _ = vm.createTask(
                on: asset,
                title: title,
                eta: eta,
                assignee: assignee,
                requiresPhoto: requiresPhoto,
                createdBy: current
            )
        }

        HapticService.taskCompleted()
        dismiss()
    }
}
