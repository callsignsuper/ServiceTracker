import UIKit

/// Generates a "ServiceTrack Passport" PDF for an asset: header, service history, completed tasks, and photos.
enum PDFExportService {

    static func generatePassport(for asset: Asset) -> Data {
        let pageWidth: CGFloat = 612   // US Letter
        let pageHeight: CGFloat = 792
        let margin: CGFloat = 50
        let contentWidth = pageWidth - margin * 2

        let renderer = UIGraphicsPDFRenderer(
            bounds: CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
        )

        return renderer.pdfData { ctx in
            var y = beginPage(ctx: ctx, pageHeight: pageHeight, margin: margin)

            // -- Header --
            y = drawTitle("ServiceTrack Passport", at: y, margin: margin)
            y = drawSubtitle(asset.name, at: y, margin: margin)

            if let year = asset.year, let make = asset.make, let model = asset.model {
                y = drawLine("\(year) \(make) \(model)", at: y, margin: margin)
            } else if let address = asset.address {
                y = drawLine(address, at: y, margin: margin)
            }
            y = drawLine("Type: \(asset.type.displayName)", at: y, margin: margin)
            if let mileage = asset.currentMileage {
                y = drawLine("\(Int(mileage).formatted()) \(asset.type.trackingUnit)", at: y, margin: margin)
            }
            y = drawLine("Generated: \(Date().formatted(date: .long, time: .omitted))", at: y, margin: margin)
            y += 20

            // -- Service History --
            let records = asset.serviceRecords.sorted { $0.date > $1.date }
            if !records.isEmpty {
                y = drawSectionHeader("Service History (\(records.count))", at: y, margin: margin, pageHeight: pageHeight, ctx: ctx)
                for record in records {
                    if y > pageHeight - 80 { y = beginPage(ctx: ctx, pageHeight: pageHeight, margin: margin) }
                    y = drawServiceRecord(record, at: y, width: contentWidth, margin: margin)
                }
                y += 10
            }

            // -- Completed Tasks --
            let completed = asset.tasks
                .filter { $0.status == .completed }
                .sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
            if !completed.isEmpty {
                if y > pageHeight - 100 { y = beginPage(ctx: ctx, pageHeight: pageHeight, margin: margin) }
                y = drawSectionHeader("Completed Tasks (\(completed.count))", at: y, margin: margin, pageHeight: pageHeight, ctx: ctx)
                for task in completed {
                    if y > pageHeight - 80 { y = beginPage(ctx: ctx, pageHeight: pageHeight, margin: margin) }
                    y = drawCompletedTask(task, at: y, width: contentWidth, margin: margin)
                }
                y += 10
            }

            // -- Photo Thumbnails --
            let photos = completed.compactMap(\.completionPhotoData)
            if !photos.isEmpty {
                y = beginPage(ctx: ctx, pageHeight: pageHeight, margin: margin)
                y = drawSectionHeader("Completion Photos", at: y, margin: margin, pageHeight: pageHeight, ctx: ctx)
                y = drawPhotoGrid(photos, at: y, width: contentWidth, margin: margin, pageHeight: pageHeight, ctx: ctx)
            }
        }
    }

    // MARK: - Drawing Helpers

    @discardableResult
    private static func beginPage(ctx: UIGraphicsPDFRendererContext, pageHeight: CGFloat, margin: CGFloat) -> CGFloat {
        ctx.beginPage()
        return margin
    }

    private static func drawTitle(_ text: String, at y: CGFloat, margin: CGFloat) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24, weight: .bold),
            .foregroundColor: UIColor.label
        ]
        let str = NSAttributedString(string: text, attributes: attrs)
        str.draw(at: CGPoint(x: margin, y: y))
        return y + str.size().height + 8
    }

    private static func drawSubtitle(_ text: String, at y: CGFloat, margin: CGFloat) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 18, weight: .semibold),
            .foregroundColor: UIColor.label
        ]
        let str = NSAttributedString(string: text, attributes: attrs)
        str.draw(at: CGPoint(x: margin, y: y))
        return y + str.size().height + 4
    }

    private static func drawLine(_ text: String, at y: CGFloat, margin: CGFloat) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .regular),
            .foregroundColor: UIColor.secondaryLabel
        ]
        let str = NSAttributedString(string: text, attributes: attrs)
        str.draw(at: CGPoint(x: margin, y: y))
        return y + str.size().height + 3
    }

    private static func drawSectionHeader(_ text: String, at y: CGFloat, margin: CGFloat, pageHeight: CGFloat, ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .bold),
            .foregroundColor: UIColor.label
        ]
        let str = NSAttributedString(string: text, attributes: attrs)
        str.draw(at: CGPoint(x: margin, y: y))

        // Underline
        let lineY = y + str.size().height + 4
        let path = UIBezierPath()
        path.move(to: CGPoint(x: margin, y: lineY))
        path.addLine(to: CGPoint(x: 612 - margin, y: lineY))
        UIColor.separator.setStroke()
        path.lineWidth = 0.5
        path.stroke()

        return lineY + 8
    }

    private static func drawServiceRecord(_ record: ServiceRecord, at y: CGFloat, width: CGFloat, margin: CGFloat) -> CGFloat {
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11, weight: .semibold),
            .foregroundColor: UIColor.label
        ]
        let detailAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .regular),
            .foregroundColor: UIColor.secondaryLabel
        ]

        var currentY = y
        let title = NSAttributedString(string: record.title, attributes: titleAttrs)
        title.draw(at: CGPoint(x: margin, y: currentY))

        var detailParts: [String] = [record.date.formatted(date: .abbreviated, time: .omitted)]
        if let cost = record.cost { detailParts.append(String(format: "$%.2f", cost)) }
        if let performer = record.performedBy { detailParts.append(performer.name) }

        let detail = NSAttributedString(string: detailParts.joined(separator: " · "), attributes: detailAttrs)
        detail.draw(at: CGPoint(x: margin + width - detail.size().width, y: currentY))

        currentY += max(title.size().height, detail.size().height) + 6
        return currentY
    }

    private static func drawCompletedTask(_ task: ServiceTask, at y: CGFloat, width: CGFloat, margin: CGFloat) -> CGFloat {
        let titleAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11, weight: .semibold),
            .foregroundColor: UIColor.label
        ]
        let detailAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10, weight: .regular),
            .foregroundColor: UIColor.secondaryLabel
        ]

        var currentY = y
        let title = NSAttributedString(string: "✓ \(task.title)", attributes: titleAttrs)
        title.draw(at: CGPoint(x: margin, y: currentY))

        var detailParts: [String] = []
        if let date = task.completedAt { detailParts.append(date.formatted(date: .abbreviated, time: .omitted)) }
        if let by = task.completedBy { detailParts.append(by.name) }
        if let cost = task.completionCost { detailParts.append(String(format: "$%.2f", cost)) }

        let detail = NSAttributedString(string: detailParts.joined(separator: " · "), attributes: detailAttrs)
        detail.draw(at: CGPoint(x: margin + width - detail.size().width, y: currentY))

        currentY += max(title.size().height, detail.size().height)

        if let notes = task.completionNotes, !notes.isEmpty {
            let noteAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.italicSystemFont(ofSize: 9),
                .foregroundColor: UIColor.tertiaryLabel
            ]
            let note = NSAttributedString(string: notes, attributes: noteAttrs)
            let noteRect = CGRect(x: margin + 10, y: currentY, width: width - 10, height: 30)
            note.draw(in: noteRect)
            currentY += 14
        }

        return currentY + 6
    }

    private static func drawPhotoGrid(_ photos: [Data], at y: CGFloat, width: CGFloat, margin: CGFloat, pageHeight: CGFloat, ctx: UIGraphicsPDFRendererContext) -> CGFloat {
        let thumbSize: CGFloat = 140
        let spacing: CGFloat = 12
        let cols = Int(width / (thumbSize + spacing))
        var currentY = y
        var col = 0

        for photoData in photos {
            guard let image = UIImage(data: photoData) else { continue }

            if col >= cols {
                col = 0
                currentY += thumbSize + spacing
            }
            if currentY + thumbSize > pageHeight - 50 {
                currentY = beginPage(ctx: ctx, pageHeight: pageHeight, margin: margin)
                col = 0
            }

            let x = margin + CGFloat(col) * (thumbSize + spacing)
            let rect = CGRect(x: x, y: currentY, width: thumbSize, height: thumbSize)
            image.draw(in: rect)
            col += 1
        }

        return currentY + thumbSize + spacing
    }
}
