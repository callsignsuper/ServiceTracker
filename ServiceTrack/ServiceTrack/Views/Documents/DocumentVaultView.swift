import SwiftUI
import PhotosUI

struct DocumentVaultView: View {
    @Environment(\.modelContext) private var modelContext
    let asset: Asset

    @State private var showActionSheet = false
    @State private var showScanner = false
    @State private var showPhotoPicker = false
    @State private var showManualAdd = false
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var processingImage = false

    private var groupedDocuments: [(DocumentType, [Document])] {
        let docs = asset.documents
        let grouped = Dictionary(grouping: docs) { $0.type }
        return DocumentType.allCases.compactMap { type in
            guard let items = grouped[type], !items.isEmpty else { return nil }
            return (type, items.sorted { $0.createdAt > $1.createdAt })
        }
    }

    var body: some View {
        Group {
            if asset.documents.isEmpty {
                EmptyStateView(
                    systemImage: "doc.text.magnifyingglass",
                    title: "No documents yet",
                    message: "Scan receipts, warranties, and manuals for \(asset.name).",
                    actionTitle: "Add Document",
                    action: { showActionSheet = true }
                )
            } else {
                documentList
            }
        }
        .navigationTitle("Documents")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showActionSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                }
                .accessibilityLabel("Add document")
            }
        }
        .confirmationDialog("Add Document", isPresented: $showActionSheet) {
            Button("Scan Document") { showScanner = true }
            Button("Choose from Photos") { showPhotoPicker = true }
            Button("Add Manually") { showManualAdd = true }
            Button("Cancel", role: .cancel) {}
        }
        .fullScreenCover(isPresented: $showScanner) {
            DocumentScannerView { images in
                Task { await processScannedImages(images) }
            }
        }
        .photosPicker(isPresented: $showPhotoPicker, selection: $selectedPhoto, matching: .images)
        .onChange(of: selectedPhoto) { _, item in
            guard let item else { return }
            Task { await processPhotoItem(item) }
        }
        .sheet(isPresented: $showManualAdd) {
            ManualDocumentSheet(asset: asset)
        }
        .overlay {
            if processingImage {
                ZStack {
                    Color.black.opacity(0.3).ignoresSafeArea()
                    VStack(spacing: 12) {
                        ProgressView()
                        Text("Scanning text...")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(24)
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
        }
    }

    @ViewBuilder
    private var documentList: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                ForEach(groupedDocuments, id: \.0) { type, docs in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 8) {
                            Image(systemName: type.systemImage)
                                .foregroundStyle(Color.forAssetType(asset.type))
                            Text(type.displayName)
                                .font(.headline)
                        }
                        .padding(.horizontal, 4)

                        ForEach(docs) { doc in
                            NavigationLink {
                                DocumentDetailView(document: doc)
                            } label: {
                                documentRow(doc)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
    }

    @ViewBuilder
    private func documentRow(_ doc: Document) -> some View {
        HStack(spacing: 12) {
            if let data = doc.imageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 52, height: 52)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(Color(uiColor: .tertiarySystemFill))
                    .frame(width: 52, height: 52)
                    .overlay {
                        Image(systemName: doc.type.systemImage)
                            .foregroundStyle(.secondary)
                    }
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(doc.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Text(doc.createdAt.monthDay)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    if let cost = doc.extractedCost {
                        Text("·").foregroundStyle(.secondary)
                        Text(String(format: "$%.2f", cost))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    if let vendor = doc.extractedVendor {
                        Text("·").foregroundStyle(.secondary)
                        Text(vendor)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - Processing

    private func processScannedImages(_ images: [UIImage]) async {
        processingImage = true
        defer { processingImage = false }

        for (i, image) in images.enumerated() {
            let result = await OCRService.shared.extractFields(from: image)
            let doc = Document(
                title: result.vendor ?? "Scan \(i + 1)",
                type: result.cost != nil ? .receipt : .other,
                imageData: image.jpegData(compressionQuality: 0.85)
            )
            doc.extractedText = result.fullText
            doc.extractedCost = result.cost
            doc.extractedDate = result.date
            doc.extractedVendor = result.vendor
            doc.asset = asset
            modelContext.insert(doc)
        }
        try? modelContext.save()
    }

    private func processPhotoItem(_ item: PhotosPickerItem) async {
        processingImage = true
        defer { processingImage = false; selectedPhoto = nil }

        guard let data = try? await item.loadTransferable(type: Data.self),
              let image = UIImage(data: data) else { return }

        let result = await OCRService.shared.extractFields(from: image)
        let doc = Document(
            title: result.vendor ?? "Photo Document",
            type: result.cost != nil ? .receipt : .other,
            imageData: image.jpegData(compressionQuality: 0.85)
        )
        doc.extractedText = result.fullText
        doc.extractedCost = result.cost
        doc.extractedDate = result.date
        doc.extractedVendor = result.vendor
        doc.asset = asset
        modelContext.insert(doc)
        try? modelContext.save()
    }
}

// MARK: - Manual Document Sheet

private struct ManualDocumentSheet: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    let asset: Asset

    @State private var title: String = ""
    @State private var type: DocumentType = .other
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Details") {
                    TextField("Title", text: $title)
                        .textInputAutocapitalization(.words)
                    Picker("Type", selection: $type) {
                        ForEach(DocumentType.allCases) { t in
                            Label(t.displayName, systemImage: t.systemImage).tag(t)
                        }
                    }
                }
                Section("Notes") {
                    TextField("Notes (optional)", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Add Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                        .disabled(title.isEmpty)
                }
            }
        }
    }

    private func save() {
        let doc = Document(title: title, type: type)
        doc.extractedText = notes.isEmpty ? nil : notes
        doc.asset = asset
        modelContext.insert(doc)
        try? modelContext.save()
        dismiss()
    }
}
