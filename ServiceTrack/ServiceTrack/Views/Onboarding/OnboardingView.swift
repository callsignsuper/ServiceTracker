import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var isCompleted: Bool

    @State private var step: Int = 0
    @State private var memberNames: [String] = [""]
    @State private var memberColors: [String] = ["purple"]
    @State private var selectedType: AssetType? = nil
    @State private var assetName: String = ""
    @State private var assetYear: String = ""
    @State private var assetMake: String = ""
    @State private var assetModel: String = ""
    @State private var assetAddress: String = ""
    @State private var hasHVAC = true
    @State private var hasWaterHeater = true
    @State private var hasRoof = true
    @State private var hasElectrical = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            // Progress dots
            HStack(spacing: 6) {
                ForEach(0..<5, id: \.self) { i in
                    Capsule()
                        .fill(i == step ? Color.accentColor : Color.secondary.opacity(0.25))
                        .frame(width: i == step ? 24 : 8, height: 8)
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: step)
                }
            }
            .padding(.top, 20)

            TabView(selection: $step) {
                welcomeStep.tag(0)
                membersStep.tag(1)
                assetTypeStep.tag(2)
                assetDetailsStep.tag(3)
                readyStep.tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(reduceMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.5, dampingFraction: 0.8), value: step)

            bottomBar
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
        }
        .background(
            LinearGradient(
                colors: [
                    Color(uiColor: .systemBackground),
                    Color.accentColor.opacity(0.08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
    }

    // MARK: - Steps

    @State private var welcomeAnim = false

    @ViewBuilder
    private var welcomeStep: some View {
        VStack(spacing: 24) {
            Spacer()
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.accentColor.opacity(0.25), .accentColor.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 200, height: 200)
                    .scaleEffect(welcomeAnim ? 1.1 : 1.0)
                    .animation(
                        reduceMotion ? nil : .easeInOut(duration: 2.4).repeatForever(autoreverses: true),
                        value: welcomeAnim
                    )
                Image(systemName: "wrench.and.screwdriver.fill")
                    .font(.system(size: 80, weight: .regular))
                    .foregroundStyle(Color.accentColor)
            }
            .onAppear { welcomeAnim = true }
            .accessibilityHidden(true)

            VStack(spacing: 10) {
                Text("Welcome to ServiceTrack")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("One app for everything you maintain.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }
            Spacer()
        }
    }

    @ViewBuilder
    private var membersStep: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                Text("Who's in your household?")
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                Text("ServiceTrack is built for families. Add yourself first.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            .padding(.top, 32)

            ScrollView {
                VStack(spacing: 12) {
                    ForEach(memberNames.indices, id: \.self) { i in
                        memberRow(index: i)
                    }

                    if memberNames.count < 6 {
                        Button {
                            memberNames.append("")
                            memberColors.append(randomColor())
                            HapticService.selection()
                        } label: {
                            Label("Add member", systemImage: "plus.circle.fill")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 24)
            }
            .scrollIndicators(.hidden)

            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private func memberRow(index: Int) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.named(memberColors[index]).opacity(0.2))
                    .frame(width: 44, height: 44)
                Text(String(memberNames[index].first ?? "?"))
                    .font(.headline)
                    .foregroundStyle(Color.named(memberColors[index]))
            }
            TextField(index == 0 ? "Your name" : "Name", text: $memberNames[index])
                .textInputAutocapitalization(.words)
            if index > 0 {
                Button {
                    memberNames.remove(at: index)
                    memberColors.remove(at: index)
                    HapticService.selection()
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    @ViewBuilder
    private var assetTypeStep: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                Text("What do you maintain?")
                    .font(.title)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                Text("Pick one to start. You can add more later.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 32)

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible(), spacing: 16)], spacing: 16) {
                ForEach(AssetType.allCases) { type in
                    Button {
                        selectedType = type
                        HapticService.selection()
                    } label: {
                        VStack(spacing: 12) {
                            Image(systemName: type.systemImage)
                                .font(.system(size: 50, weight: .regular))
                                .foregroundStyle(.white)
                                .frame(width: 100, height: 100)
                                .background(
                                    LinearGradient(
                                        colors: [
                                            Color.forAssetType(type).opacity(0.9),
                                            Color.forAssetType(type).opacity(0.6)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    in: RoundedRectangle(cornerRadius: 24, style: .continuous)
                                )
                            Text(type.displayName)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.primary)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 24, style: .continuous)
                                .fill(Color(uiColor: .secondarySystemGroupedBackground))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                                        .strokeBorder(
                                            selectedType == type ? Color.forAssetType(type) : Color.clear,
                                            lineWidth: 3
                                        )
                                }
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 24)

            Spacer()
        }
    }

    @ViewBuilder
    private var assetDetailsStep: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text("Tell us about it")
                        .font(.title)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                    if let t = selectedType {
                        Text("A few quick details for your \(t.displayName.lowercased()).")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.top, 32)

                VStack(spacing: 12) {
                    detailField("Name (e.g. Honda CR-V, 123 Oak St)", text: $assetName)

                    if selectedType != .home {
                        detailField("Year", text: $assetYear, keyboardType: .numberPad)
                        detailField("Make", text: $assetMake)
                        detailField("Model", text: $assetModel)
                    } else {
                        detailField("Address", text: $assetAddress)

                        VStack(alignment: .leading, spacing: 6) {
                            Text("Systems in your home")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 4)

                            VStack(spacing: 0) {
                                Toggle("HVAC (Heating/Cooling)", isOn: $hasHVAC)
                                    .padding(.vertical, 10)
                                Divider()
                                Toggle("Water Heater", isOn: $hasWaterHeater)
                                    .padding(.vertical, 10)
                                Divider()
                                Toggle("Roof", isOn: $hasRoof)
                                    .padding(.vertical, 10)
                                Divider()
                                Toggle("Electrical Panel", isOn: $hasElectrical)
                                    .padding(.vertical, 10)
                            }
                            .padding(.horizontal, 14)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        }
                    }
                }
                .padding(.horizontal, 24)

                Spacer(minLength: 60)
            }
        }
    }

    @ViewBuilder
    private func detailField(_ label: String, text: Binding<String>, keyboardType: UIKeyboardType = .default) -> some View {
        TextField(label, text: text)
            .textInputAutocapitalization(.words)
            .keyboardType(keyboardType)
            .padding(14)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    @State private var readyAnim = false

    @ViewBuilder
    private var readyStep: some View {
        VStack(spacing: 24) {
            Spacer()

            ThreeRingsView(safe: readyAnim ? 1.0 : 0, fresh: readyAnim ? 1.0 : 0, shared: readyAnim ? 0.5 : 0, size: .large)
                .animation(reduceMotion ? .easeInOut(duration: 0.4) : .easeInOut(duration: 1.2), value: readyAnim)

            VStack(spacing: 10) {
                Text("You're all set")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Text("Your household is ready. Start adding tasks and watch the rings close.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            Spacer()
        }
        .onAppear {
            readyAnim = true
            HapticService.allRingsClosed()
        }
    }

    // MARK: - Bottom bar

    @ViewBuilder
    private var bottomBar: some View {
        HStack(spacing: 12) {
            if step > 0 {
                Button {
                    withAnimation { step -= 1 }
                } label: {
                    Image(systemName: "chevron.left")
                        .frame(width: 50, height: 50)
                        .background(.thinMaterial, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")
            }

            WarmthButton(
                title: ctaTitle,
                systemImage: step < 4 ? "arrow.right" : "sparkles",
                action: advance
            )
            .disabled(!canAdvance)
            .opacity(canAdvance ? 1 : 0.5)
        }
    }

    private var ctaTitle: String {
        switch step {
        case 0: return "Get Started"
        case 1: return "Next"
        case 2: return "Next"
        case 3: return "Next"
        case 4: return "Let's Go"
        default: return "Next"
        }
    }

    private var canAdvance: Bool {
        switch step {
        case 0: return true
        case 1: return !memberNames.isEmpty && !memberNames[0].trimmingCharacters(in: .whitespaces).isEmpty
        case 2: return selectedType != nil
        case 3:
            if selectedType == .home {
                return !assetName.isEmpty
            } else {
                return !assetName.isEmpty
            }
        case 4: return true
        default: return false
        }
    }

    private func advance() {
        if step < 4 {
            withAnimation { step += 1 }
            HapticService.selection()
        } else {
            completeOnboarding()
        }
    }

    private func completeOnboarding() {
        // Create household
        let hvm = HouseholdViewModel(modelContext: modelContext)
        let household = hvm.ensureHousehold()

        // Members
        for (i, name) in memberNames.enumerated() {
            let trimmed = name.trimmingCharacters(in: .whitespaces)
            if !trimmed.isEmpty {
                let member = HouseholdMember(
                    name: trimmed,
                    avatarColor: memberColors[safe: i] ?? "blue",
                    isCurrentUser: i == 0
                )
                member.household = household
                modelContext.insert(member)
            }
        }
        try? modelContext.save()

        // First asset
        if let type = selectedType {
            let avm = AssetViewModel(modelContext: modelContext)
            let current = household.members.first(where: { $0.isCurrentUser })
            let asset = avm.createAsset(
                in: household,
                name: assetName,
                type: type,
                year: Int(assetYear),
                make: assetMake.isEmpty ? nil : assetMake,
                model: assetModel.isEmpty ? nil : assetModel,
                address: type == .home ? (assetAddress.isEmpty ? nil : assetAddress) : nil,
                createdBy: current
            )
            if type == .home {
                if hasHVAC { _ = avm.addSubAsset(to: asset, name: "HVAC") }
                if hasWaterHeater { _ = avm.addSubAsset(to: asset, name: "Water Heater") }
                if hasRoof { _ = avm.addSubAsset(to: asset, name: "Roof") }
                if hasElectrical { _ = avm.addSubAsset(to: asset, name: "Electrical Panel") }
            }
        }

        // Request notifications
        Task {
            _ = await NotificationService.shared.requestAuthorization()
        }

        HapticService.allRingsClosed()
        isCompleted = true
    }

    private func randomColor() -> String {
        ["blue", "orange", "teal", "purple", "pink", "mint", "indigo"].randomElement() ?? "blue"
    }
}

fileprivate extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
