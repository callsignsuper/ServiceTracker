import SwiftUI
import SwiftData

struct AssignTaskSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var households: [Household]

    let task: ServiceTask
    var onAssigned: (() -> Void)? = nil

    private var members: [HouseholdMember] {
        households.first?.members ?? []
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Assign to") {
                    ForEach(members) { member in
                        Button {
                            assign(to: member)
                        } label: {
                            HStack {
                                ZStack {
                                    Circle()
                                        .fill(Color.named(member.avatarColor).opacity(0.2))
                                        .frame(width: 36, height: 36)
                                    Text(String(member.name.first ?? "?"))
                                        .font(.headline)
                                        .foregroundStyle(Color.named(member.avatarColor))
                                }
                                Text(member.name)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if task.assignee?.id == member.id {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(Color.healthGreen)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(task.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func assign(to member: HouseholdMember) {
        let vm = TaskViewModel(modelContext: modelContext)
        vm.reassign(task, to: member)

        // Notify the new assignee
        let current = households.first?.members.first(where: { $0.isCurrentUser }) ?? households.first?.members.first
        if member.id != current?.id, let assetName = task.asset?.name {
            Task {
                await NotificationService.shared.notifyTaskAssigned(
                    from: current?.name ?? "Someone",
                    taskTitle: task.title,
                    assetName: assetName,
                    taskId: task.id
                )
            }
        }

        HapticService.selection()
        onAssigned?()
        dismiss()
    }
}
