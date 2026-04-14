import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var households: [Household]

    @State private var householdName: String = ""
    @State private var showAddMember = false
    @State private var newMemberName: String = ""
    @State private var newMemberColor: String = "blue"
    @State private var notificationsOn: Bool = true
    @State private var memberToDelete: HouseholdMember? = nil
    @State private var showPrivacy = false
    @State private var showSupport = false
    @State private var calendarSync: Bool = UserDefaults.standard.bool(forKey: "calendar.sync.enabled")

    private var household: Household? { households.first }

    var body: some View {
        NavigationStack {
            Form {
                Section("Household") {
                    TextField("Household name", text: $householdName)
                        .onSubmit { saveHouseholdName() }
                }

                Section("Members") {
                    if let household {
                        ForEach(household.members) { member in
                            HStack {
                                ZStack {
                                    Circle()
                                        .fill(Color.named(member.avatarColor).opacity(0.2))
                                        .frame(width: 36, height: 36)
                                    Text(String(member.name.first ?? "?"))
                                        .font(.headline)
                                        .foregroundStyle(Color.named(member.avatarColor))
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(member.name)
                                    if member.isCurrentUser {
                                        Text("You")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                            }
                        }
                        .onDelete { offsets in
                            for i in offsets {
                                let m = household.members[i]
                                if !m.isCurrentUser {
                                    memberToDelete = m
                                }
                            }
                        }
                    }

                    Button {
                        showAddMember = true
                    } label: {
                        Label("Add Member", systemImage: "person.badge.plus")
                    }
                }

                Section("Notifications") {
                    Toggle("Enable notifications", isOn: $notificationsOn)
                        .onChange(of: notificationsOn) { _, newValue in
                            if newValue {
                                Task {
                                    _ = await NotificationService.shared.requestAuthorization()
                                }
                            }
                        }
                }

                Section("Calendar") {
                    Toggle("Sync tasks to Calendar", isOn: $calendarSync)
                        .onChange(of: calendarSync) { _, newValue in
                            UserDefaults.standard.set(newValue, forKey: "calendar.sync.enabled")
                            if newValue {
                                Task { _ = await CalendarService.requestAccess() }
                            }
                        }
                }

                Section("About") {
                    LabeledContent("Version", value: "1.1.0")
                    LabeledContent("Tagline", value: "One app for everything you maintain.")
                    Button("Privacy Policy") { showPrivacy = true }
                    Button("Support") { showSupport = true }
                }

                #if DEBUG
                Section("Debug") {
                    Button("Reset Onboarding", role: .destructive) {
                        UserDefaults.standard.set(false, forKey: "onboarding.completed")
                        exit(0)
                    }
                }
                #endif
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                householdName = household?.name ?? ""
            }
            .sheet(isPresented: $showAddMember) {
                addMemberSheet
            }
            .sheet(isPresented: $showPrivacy) {
                BundledWebSheet(title: "Privacy Policy", resource: "privacy")
            }
            .sheet(isPresented: $showSupport) {
                BundledWebSheet(title: "Support", resource: "support")
            }
            .alert(
                "Remove \(memberToDelete?.name ?? "member")?",
                isPresented: Binding(
                    get: { memberToDelete != nil },
                    set: { if !$0 { memberToDelete = nil } }
                )
            ) {
                Button("Cancel", role: .cancel) { memberToDelete = nil }
                Button("Remove", role: .destructive) {
                    if let member = memberToDelete {
                        modelContext.delete(member)
                        try? modelContext.save()
                    }
                    memberToDelete = nil
                }
            } message: {
                Text("Their task history will be kept.")
            }
        }
    }

    @ViewBuilder
    private var addMemberSheet: some View {
        NavigationStack {
            Form {
                Section("New Member") {
                    TextField("Name", text: $newMemberName)
                        .textInputAutocapitalization(.words)
                    Picker("Color", selection: $newMemberColor) {
                        ForEach(["blue", "orange", "teal", "purple", "pink", "mint", "indigo", "green"], id: \.self) { c in
                            HStack {
                                Circle().fill(Color.named(c)).frame(width: 16, height: 16)
                                Text(c.capitalized)
                            }
                            .tag(c)
                        }
                    }
                }
            }
            .navigationTitle("Add Member")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { showAddMember = false }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        addMember()
                    }
                    .fontWeight(.semibold)
                    .disabled(newMemberName.isEmpty)
                }
            }
        }
    }

    private func saveHouseholdName() {
        let vm = HouseholdViewModel(modelContext: modelContext)
        vm.updateHouseholdName(householdName)
        HapticService.selection()
    }

    private func addMember() {
        let vm = HouseholdViewModel(modelContext: modelContext)
        vm.addMember(name: newMemberName, avatarColor: newMemberColor)
        HapticService.taskAssigned()
        newMemberName = ""
        newMemberColor = "blue"
        showAddMember = false
    }
}
