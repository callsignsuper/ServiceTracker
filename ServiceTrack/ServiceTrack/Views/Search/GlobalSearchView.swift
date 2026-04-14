import SwiftUI
import SwiftData

struct GlobalSearchView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: SearchViewModel?
    @FocusState private var isSearchFocused: Bool

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel {
                    searchContent(vm)
                }
            }
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                }
            }
            .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
        }
        .onAppear {
            if viewModel == nil {
                viewModel = SearchViewModel(modelContext: modelContext)
            }
            isSearchFocused = true
        }
    }

    @ViewBuilder
    private func searchContent(_ vm: SearchViewModel) -> some View {
        VStack(spacing: 0) {
            searchBar(vm)

            if vm.isQueryEmpty {
                emptyPrompt
            } else if !vm.hasResults && !vm.isSearching {
                noResults(vm.query)
            } else {
                resultsList(vm)
            }
        }
    }

    @ViewBuilder
    private func searchBar(_ vm: SearchViewModel) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField("Assets, tasks, events...", text: Binding(
                get: { vm.query },
                set: { vm.query = $0 }
            ))
            .focused($isSearchFocused)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()

            if !vm.isQueryEmpty {
                Button {
                    vm.query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    @ViewBuilder
    private var emptyPrompt: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("Search everything")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("Find assets, tasks, and household activity.")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
            Spacer()
        }
    }

    @ViewBuilder
    private func noResults(_ query: String) -> some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("No results for \"\(query)\"")
                .font(.headline)
                .foregroundStyle(.secondary)
            Spacer()
        }
    }

    @ViewBuilder
    private func resultsList(_ vm: SearchViewModel) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                if !vm.assetResults.isEmpty {
                    resultSection(title: "Assets", systemImage: "square.grid.2x2.fill") {
                        ForEach(vm.assetResults.prefix(5)) { asset in
                            NavigationLink {
                                AssetDetailView(asset: asset)
                            } label: {
                                SearchResultRow.asset(asset)
                            }
                            .buttonStyle(.plain)
                        }
                        if vm.assetResults.count > 5 {
                            seeAllRow(count: vm.assetResults.count)
                        }
                    }
                }

                if !vm.taskResults.isEmpty {
                    resultSection(title: "Tasks", systemImage: "checklist") {
                        ForEach(vm.taskResults.prefix(5)) { task in
                            NavigationLink {
                                TaskDetailView(task: task)
                            } label: {
                                SearchResultRow.task(task)
                            }
                            .buttonStyle(.plain)
                        }
                        if vm.taskResults.count > 5 {
                            seeAllRow(count: vm.taskResults.count)
                        }
                    }
                }

                if !vm.eventResults.isEmpty {
                    resultSection(title: "Activity", systemImage: "clock.fill") {
                        ForEach(vm.eventResults.prefix(5)) { event in
                            SearchResultRow.event(event)
                        }
                        if vm.eventResults.count > 5 {
                            seeAllRow(count: vm.eventResults.count)
                        }
                    }
                }
            }
            .padding(16)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    @ViewBuilder
    private func resultSection<Content: View>(title: String, systemImage: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
            }
            content()
        }
    }

    @ViewBuilder
    private func seeAllRow(count: Int) -> some View {
        Text("See all \(count) results")
            .font(.caption)
            .foregroundStyle(.blue)
            .padding(.leading, 4)
    }
}
