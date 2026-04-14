import SwiftUI
import SwiftData

/// The primary view. This IS the app.
struct FeedView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \HouseholdEvent.timestamp, order: .reverse) private var events: [HouseholdEvent]
    @Query private var households: [Household]

    @State private var ringState = FeedViewModel.RingState(safe: 1, fresh: 1, shared: 0)
    @State private var overdueTasks: [ServiceTask] = []
    @State private var showConfetti = false
    @State private var lastAllClosedState = false
    @State private var showCreateTask = false
    @State private var showReassignSheet = false
    @State private var showSettings = false
    @State private var showSearch = false
    @State private var taskToReassign: ServiceTask?
    @State private var heroEventID: UUID?

    @Namespace private var feedNamespace

    var body: some View {
        NavigationStack {
            Group {
                if events.isEmpty && overdueTasks.isEmpty && households.first?.assets.isEmpty ?? true {
                    EmptyStateView(
                        systemImage: "sparkles",
                        title: "Your household is ready",
                        message: "Add your first asset and start your first task to see your feed come alive.",
                        actionTitle: "Create Task",
                        action: { showCreateTask = true }
                    )
                } else {
                    feedList
                }
            }
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                    .accessibilityLabel("Settings")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    HStack(spacing: 16) {
                        Button {
                            showSearch = true
                        } label: {
                            Image(systemName: "magnifyingglass")
                        }
                        .accessibilityLabel("Search")

                        Button {
                            showCreateTask = true
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                        }
                        .accessibilityLabel("Create task")
                    }
                }
            }
            .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
            .refreshable { recompute() }
            .onAppear { recompute() }
            .onChange(of: events) { _, _ in recompute() }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .fullScreenCover(isPresented: $showSearch) {
                GlobalSearchView()
            }
            .sheet(isPresented: $showCreateTask) {
                CreateTaskView()
            }
            .sheet(isPresented: $showReassignSheet) {
                if let task = taskToReassign {
                    AssignTaskSheet(task: task) {
                        taskToReassign = nil
                        recompute()
                    }
                }
            }
            .overlay(alignment: .center) {
                if showConfetti {
                    ConfettiView()
                        .allowsHitTesting(false)
                        .transition(.opacity)
                }
            }
        }
    }

    @ViewBuilder
    private var feedList: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                HouseholdHealthRingsView(state: ringState, overdueCount: overdueTasks.count)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)

                if !overdueTasks.isEmpty {
                    // Pinned cards use List's swipe actions semantically; we render
                    // them with a simpler non-list row here since we're in ScrollView.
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
                        ForEach(overdueTasks) { task in
                            OverdueCard(
                                task: task,
                                onComplete: { completeTask(task) },
                                onSnooze: { snoozeTask(task) },
                                onReassign: {
                                    taskToReassign = task
                                    showReassignSheet = true
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }

                ForEach(events) { event in
                    FeedCardView(event: event, heroNamespace: feedNamespace)
                        .padding(.horizontal, 16)
                        .transition(.asymmetric(
                            insertion: event.id == heroEventID
                                ? .scale(scale: 0.7, anchor: .top)
                                    .combined(with: .opacity)
                                    .animation(.spring(response: 0.6, dampingFraction: 0.75))
                                : event.photoData != nil
                                    ? .scale(scale: 0.85, anchor: .top).combined(with: .opacity)
                                    : .move(edge: .top).combined(with: .opacity),
                            removal: .opacity
                        ))
                        .onAppear {
                            if event.id == heroEventID {
                                // Clear hero state after the animation completes
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                                    heroEventID = nil
                                }
                            }
                        }
                }

                Color.clear.frame(height: 60)
            }
            .padding(.vertical, 8)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Logic

    private func recompute() {
        guard let context = households.first?.modelContext ?? modelContext as ModelContext? else { return }
        let fvm = FeedViewModel(modelContext: context)
        let newState = fvm.computeRingState()
        let overdue = fvm.fetchOverdueTasks()

        withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
            ringState = newState
            overdueTasks = overdue
        }

        // Detect transition from not-all-closed → all-closed and fire confetti
        if newState.allClosed && !lastAllClosedState {
            triggerConfetti()
        }
        lastAllClosedState = newState.allClosed
    }

    private func completeTask(_ task: ServiceTask) {
        let vm = TaskViewModel(modelContext: modelContext)
        let currentMember = households.first?.members.first(where: { $0.isCurrentUser }) ?? households.first?.members.first
        let event = vm.complete(task, by: currentMember)
        heroEventID = event.id
        HapticService.taskCompleted()
        recompute()
    }

    private func snoozeTask(_ task: ServiceTask) {
        let vm = TaskViewModel(modelContext: modelContext)
        vm.snooze(task, days: 1)
        recompute()
    }

    private func triggerConfetti() {
        HapticService.allRingsClosed()
        withAnimation(.easeIn(duration: 0.2)) { showConfetti = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut(duration: 0.8)) { showConfetti = false }
        }
    }
}

/// Overdue card used inline in the scroll view (not a List).
private struct OverdueCard: View {
    let task: ServiceTask
    let onComplete: () -> Void
    let onSnooze: () -> Void
    let onReassign: () -> Void

    var body: some View {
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
            Button(action: onComplete) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Color.healthGreen)
            }
            .accessibilityLabel("Complete task")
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
        .contextMenu {
            Button {
                onComplete()
            } label: {
                Label("Complete", systemImage: "checkmark.circle")
            }
            Button {
                onSnooze()
            } label: {
                Label("Snooze 1 day", systemImage: "moon.zzz")
            }
            Button {
                onReassign()
            } label: {
                Label("Reassign", systemImage: "person.2")
            }
        }
    }
}

/// Lightweight confetti overlay — respects Reduce Motion.
struct ConfettiView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var animate = false

    let emojis = ["🎉", "✨", "🌿", "🏠", "❤️", "👏"]

    var body: some View {
        if reduceMotion {
            // Simple message instead of animation
            Text("🎉  All rings closed  🎉")
                .font(.title3)
                .fontWeight(.bold)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(.regularMaterial, in: Capsule())
        } else {
            ZStack {
                ForEach(0..<28) { i in
                    Text(emojis[i % emojis.count])
                        .font(.title)
                        .offset(
                            x: animate ? CGFloat.random(in: -200...200) : 0,
                            y: animate ? CGFloat.random(in: -400 ... 0) : 0
                        )
                        .opacity(animate ? 0 : 1)
                        .animation(
                            .easeOut(duration: Double.random(in: 1.2...2.2)).delay(Double(i) * 0.02),
                            value: animate
                        )
                }
            }
            .onAppear { animate = true }
        }
    }
}
