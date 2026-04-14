import SwiftUI
import SwiftData

struct TaskDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var households: [Household]

    let task: ServiceTask
    var onCompleteWithEvent: ((UUID) -> Void)? = nil

    @State private var showCompletion = false
    @State private var showReassign = false
    @State private var calendarAdded = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                header

                if let asset = task.asset {
                    // Context briefing
                    if task.contextLastBrand != nil || task.contextLastSize != nil || task.contextNotes != nil {
                        briefingCard
                    }

                    // Asset link
                    NavigationLink {
                        AssetDetailView(asset: asset)
                    } label: {
                        HStack {
                            AssetIconView(type: asset.type, size: 40)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(asset.name)
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundStyle(.primary)
                                Text(asset.type.displayName)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(.tertiary)
                        }
                        .padding(14)
                        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }

                if task.status != .completed {
                    VStack(spacing: 10) {
                        WarmthButton(title: "Mark Done", systemImage: "checkmark.circle.fill", action: {
                            showCompletion = true
                        })

                        HStack(spacing: 10) {
                            Button {
                                snooze()
                            } label: {
                                Label("Snooze", systemImage: "moon.zzz")
                                    .frame(maxWidth: .infinity, minHeight: 44)
                            }
                            .buttonStyle(.bordered)

                            Button {
                                showReassign = true
                            } label: {
                                Label("Reassign", systemImage: "person.2")
                                    .frame(maxWidth: .infinity, minHeight: 44)
                            }
                            .buttonStyle(.bordered)
                        }

                        Button {
                            addToCalendar()
                        } label: {
                            Label(
                                calendarAdded ? "Added to Calendar" : "Add to Calendar",
                                systemImage: calendarAdded ? "checkmark.circle.fill" : "calendar.badge.plus"
                            )
                            .frame(maxWidth: .infinity, minHeight: 44)
                        }
                        .buttonStyle(.bordered)
                        .disabled(calendarAdded)
                    }
                    .padding(.top, 8)
                }
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
        .navigationTitle("Task")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCompletion) {
            TaskCompletionView(task: task, onComplete: {
                dismiss()
            }, onCompleteWithEvent: onCompleteWithEvent)
        }
        .sheet(isPresented: $showReassign) {
            AssignTaskSheet(task: task)
        }
    }

    @ViewBuilder
    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(task.title)
                .font(.title)
                .fontWeight(.bold)

            HStack(spacing: 8) {
                Label(task.eta.displayName, systemImage: "calendar")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if let assignee = task.assignee {
                    Text("·").foregroundStyle(.tertiary)
                    Label(assignee.name, systemImage: "person.fill")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                if task.isOverdue {
                    Text("·").foregroundStyle(.tertiary)
                    Label("Overdue", systemImage: "exclamationmark.circle")
                        .font(.caption)
                        .foregroundStyle(Color.healthRed)
                }
            }

            if let description = task.taskDescription, !description.isEmpty {
                Text(description)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
    }

    @ViewBuilder
    private var briefingCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "doc.text.fill")
                    .foregroundStyle(.blue)
                Text("Briefing")
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }

            if let brand = task.contextLastBrand {
                HStack {
                    Text("Brand").foregroundStyle(.secondary)
                    Spacer()
                    Text(brand).fontWeight(.medium)
                }
                .font(.caption)
            }
            if let size = task.contextLastSize {
                HStack {
                    Text("Size").foregroundStyle(.secondary)
                    Spacer()
                    Text(size).fontWeight(.medium)
                }
                .font(.caption)
            }
            if let notes = task.contextNotes {
                Text(notes)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func snooze() {
        let vm = TaskViewModel(modelContext: modelContext)
        vm.snooze(task, days: 1)
        HapticService.swipeAction()
        dismiss()
    }

    private func addToCalendar() {
        Task {
            let assetName = task.asset?.name ?? "Asset"
            let title = "\(task.title) — \(assetName)"
            let dueDate = dueDate(for: task)
            if let eventID = await CalendarService.createEvent(title: title, date: dueDate, notes: task.taskDescription) {
                task.calendarEventIdentifier = eventID
                try? modelContext.save()
                calendarAdded = true
                HapticService.selection()
            }
        }
    }

    private func dueDate(for task: ServiceTask) -> Date {
        guard let days = task.eta.overdueAfterDays else { return task.createdAt }
        return Calendar.current.date(byAdding: .day, value: days, to: task.createdAt) ?? task.createdAt
    }
}
