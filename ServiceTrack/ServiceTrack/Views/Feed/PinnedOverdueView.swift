import SwiftUI
import SwiftData

/// Pinned overdue task cards at the top of the feed. Can't scroll past.
struct PinnedOverdueView: View {
    let tasks: [ServiceTask]
    let onComplete: (ServiceTask) -> Void
    let onSnooze: (ServiceTask) -> Void
    let onReassign: (ServiceTask) -> Void

    var body: some View {
        if tasks.isEmpty {
            EmptyView()
        } else {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .foregroundStyle(Color.healthRed)
                    Text("Overdue")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.healthRed)
                    Spacer()
                }
                .padding(.horizontal, 4)

                VStack(spacing: 10) {
                    ForEach(tasks) { task in
                        overdueRow(for: task)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func overdueRow(for task: ServiceTask) -> some View {
        HStack(spacing: 12) {
            if let type = task.asset?.type {
                AssetIconView(type: type, size: 40)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .lineLimit(1)
                if let assetName = task.asset?.name {
                    Text(assetName)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
            Spacer()
            if let assignee = task.assignee {
                Text(assignee.name)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .background {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.healthRed.opacity(0.08))
        }
        .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.healthRed.opacity(0.25), lineWidth: 1)
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button {
                HapticService.taskCompleted()
                onComplete(task)
            } label: {
                Label("Done", systemImage: "checkmark")
            }
            .tint(.healthGreen)
        }
        .swipeActions(edge: .leading) {
            Button {
                HapticService.swipeAction()
                onSnooze(task)
            } label: {
                Label("Snooze", systemImage: "moon.zzz")
            }
            .tint(.orange)

            Button {
                HapticService.swipeAction()
                onReassign(task)
            } label: {
                Label("Reassign", systemImage: "person.2.fill")
            }
            .tint(.blue)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Overdue: \(task.title)\(task.asset.map { ", " + $0.name } ?? "")")
    }
}
