import SwiftUI
import SwiftData

struct TaskCompletionView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var households: [Household]

    let task: ServiceTask
    var onComplete: () -> Void = {}
    var onCompleteWithEvent: ((UUID) -> Void)? = nil

    @State private var photoData: Data? = nil
    @State private var notes: String = ""
    @State private var costText: String = ""
    @State private var isCompleting = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Photo\(task.requiresPhoto ? " (required)" : "")") {
                    PhotoCaptureView(imageData: $photoData)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section("Notes (optional)") {
                    TextField("What did you do?", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                Section("Cost (optional)") {
                    TextField("$0.00", text: $costText)
                        .keyboardType(.decimalPad)
                }
            }
            .navigationTitle("Complete Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        complete()
                    } label: {
                        if isCompleting {
                            ProgressView()
                        } else {
                            Text("Done")
                                .fontWeight(.semibold)
                        }
                    }
                    .disabled(task.requiresPhoto && photoData == nil)
                }
            }
        }
    }

    private func complete() {
        isCompleting = true
        let vm = TaskViewModel(modelContext: modelContext)
        let current = households.first?.members.first(where: { $0.isCurrentUser }) ?? households.first?.members.first
        let cost = Double(costText.replacingOccurrences(of: "$", with: "").trimmingCharacters(in: .whitespaces))

        let event = vm.complete(task, by: current, photoData: photoData, notes: notes.isEmpty ? nil : notes, cost: cost)
        onCompleteWithEvent?(event.id)

        // Push notification to creator (if not the current user)
        if let creator = task.createdBy,
           creator.id != current?.id,
           let assetName = task.asset?.name
        {
            Task {
                await NotificationService.shared.notifyTaskCompleted(
                    completer: current?.name ?? "Someone",
                    taskTitle: task.title,
                    assetName: assetName,
                    taskId: task.id
                )
            }
        }

        HapticService.taskCompleted()
        onComplete()
        dismiss()
    }
}
