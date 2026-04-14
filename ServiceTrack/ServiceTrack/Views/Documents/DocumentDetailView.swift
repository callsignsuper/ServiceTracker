import SwiftUI

struct DocumentDetailView: View {
    @Environment(\.modelContext) private var modelContext
    let document: Document

    @State private var editTitle: String = ""
    @State private var editCost: String = ""
    @State private var editVendor: String = ""
    @State private var editDate: Date = Date()
    @State private var editType: DocumentType = .other
    @State private var isEditing = false
    @State private var showFullImage = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                imageSection
                metadataSection

                if let text = document.extractedText, !text.isEmpty {
                    section(title: "Extracted Text") {
                        Text(text)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }
                }
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(isEditing ? "Save" : "Edit") {
                    if isEditing {
                        saveEdits()
                    } else {
                        startEditing()
                    }
                    isEditing.toggle()
                }
            }
        }
        .fullScreenCover(isPresented: $showFullImage) {
            if let data = document.imageData, let image = UIImage(data: data) {
                PhotoZoomView(image: image)
            }
        }
    }

    @ViewBuilder
    private var imageSection: some View {
        if let data = document.imageData, let uiImage = UIImage(data: data) {
            Button { showFullImage = true } label: {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("View full document image")
        }
    }

    @ViewBuilder
    private var metadataSection: some View {
        VStack(spacing: 12) {
            if isEditing {
                editFields
            } else {
                readOnlyFields
            }
        }
        .padding(16)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    @ViewBuilder
    private var readOnlyFields: some View {
        metadataRow(label: "Title", value: document.title)
        metadataRow(label: "Type", value: document.type.displayName)
        if let cost = document.extractedCost {
            metadataRow(label: "Cost", value: String(format: "$%.2f", cost))
        }
        if let vendor = document.extractedVendor {
            metadataRow(label: "Vendor", value: vendor)
        }
        if let date = document.extractedDate {
            metadataRow(label: "Date", value: date.monthDay)
        }
        metadataRow(label: "Added", value: document.createdAt.monthDay)
    }

    @ViewBuilder
    private var editFields: some View {
        VStack(spacing: 12) {
            LabeledContent("Title") {
                TextField("Title", text: $editTitle)
                    .multilineTextAlignment(.trailing)
            }
            Picker("Type", selection: $editType) {
                ForEach(DocumentType.allCases) { t in
                    Text(t.displayName).tag(t)
                }
            }
            LabeledContent("Cost") {
                TextField("0.00", text: $editCost)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            LabeledContent("Vendor") {
                TextField("Vendor name", text: $editVendor)
                    .multilineTextAlignment(.trailing)
            }
            DatePicker("Date", selection: $editDate, displayedComponents: .date)
        }
        .font(.subheadline)
    }

    @ViewBuilder
    private func metadataRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline)
        }
    }

    @ViewBuilder
    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.headline)
                .padding(.horizontal, 4)
            content()
        }
    }

    private func startEditing() {
        editTitle = document.title
        editType = document.type
        editCost = document.extractedCost.map { String(format: "%.2f", $0) } ?? ""
        editVendor = document.extractedVendor ?? ""
        editDate = document.extractedDate ?? Date()
    }

    private func saveEdits() {
        document.title = editTitle
        document.type = editType
        document.extractedCost = Double(editCost)
        document.extractedVendor = editVendor.isEmpty ? nil : editVendor
        document.extractedDate = editDate
        try? modelContext.save()
    }
}
