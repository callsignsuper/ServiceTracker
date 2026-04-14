import SwiftUI
import SwiftData

struct AddAssetView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var households: [Household]

    @State private var selectedType: AssetType = .car
    @State private var name: String = ""
    @State private var year: String = ""
    @State private var make: String = ""
    @State private var model: String = ""
    @State private var address: String = ""
    @State private var currentMileage: String = ""
    @State private var heroPhotoData: Data? = nil

    // Home system toggles
    @State private var hasHVAC = true
    @State private var hasWaterHeater = true
    @State private var hasRoof = true
    @State private var hasElectrical = false
    private var household: Household? {
        households.first
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Type", selection: $selectedType) {
                        ForEach(AssetType.allCases) { type in
                            Label(type.displayName, systemImage: type.systemImage)
                                .tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: selectedType) { _, _ in HapticService.selection() }
                } header: {
                    Text("What are you adding?")
                }

                Section("Details") {
                    TextField("Name", text: $name)
                        .textInputAutocapitalization(.words)

                    if selectedType != .home {
                        TextField("Year", text: $year)
                            .keyboardType(.numberPad)
                        TextField("Make", text: $make)
                            .textInputAutocapitalization(.words)
                        TextField("Model", text: $model)
                            .textInputAutocapitalization(.words)
                        TextField("Current \(selectedType.trackingUnit)", text: $currentMileage)
                            .keyboardType(.decimalPad)
                    } else {
                        TextField("Address", text: $address)
                            .textInputAutocapitalization(.words)
                    }
                }

                if selectedType == .home {
                    Section("Systems") {
                        Toggle("HVAC (Heating/Cooling)", isOn: $hasHVAC)
                        Toggle("Water Heater", isOn: $hasWaterHeater)
                        Toggle("Roof", isOn: $hasRoof)
                        Toggle("Electrical Panel", isOn: $hasElectrical)
                    }
                }

                Section("Photo (optional)") {
                    PhotoCaptureView(imageData: $heroPhotoData, label: "Add hero photo")
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                }
            }
            .navigationTitle("Add Asset")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Add") {
                        save()
                    }
                    .fontWeight(.semibold)
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    private func save() {
        guard let household else { return }
        let vm = AssetViewModel(modelContext: modelContext)
        let current = household.members.first(where: { $0.isCurrentUser }) ?? household.members.first

        let yearInt = Int(year)
        let mileage = Double(currentMileage)

        let asset = vm.createAsset(
            in: household,
            name: name,
            type: selectedType,
            year: yearInt,
            make: make.isEmpty ? nil : make,
            model: model.isEmpty ? nil : model,
            address: selectedType == .home ? (address.isEmpty ? nil : address) : nil,
            currentMileage: mileage,
            heroPhotoData: heroPhotoData,
            createdBy: current
        )

        // If home: create sub-assets for toggled systems
        if selectedType == .home {
            if hasHVAC { _ = vm.addSubAsset(to: asset, name: "HVAC", type: .home) }
            if hasWaterHeater { _ = vm.addSubAsset(to: asset, name: "Water Heater", type: .home) }
            if hasRoof { _ = vm.addSubAsset(to: asset, name: "Roof", type: .home) }
            if hasElectrical { _ = vm.addSubAsset(to: asset, name: "Electrical Panel", type: .home) }
        }

        HapticService.taskCompleted()
        dismiss()
    }
}
