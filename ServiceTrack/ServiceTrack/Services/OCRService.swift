import Foundation
import Vision
import UIKit

@MainActor
final class OCRService {
    static let shared = OCRService()
    private init() {}

    struct ExtractionResult {
        var fullText: String
        var cost: Double?
        var date: Date?
        var vendor: String?
    }

    /// Recognize text in an image and extract structured fields.
    func extractFields(from image: UIImage) async -> ExtractionResult {
        let text = await recognizeText(in: image)
        let cost = extractCost(from: text)
        let date = extractDate(from: text)
        let vendor = extractVendor(from: text)
        return ExtractionResult(fullText: text, cost: cost, date: date, vendor: vendor)
    }

    // MARK: - Vision OCR

    private func recognizeText(in image: UIImage) async -> String {
        guard let cgImage = image.cgImage else { return "" }

        return await withCheckedContinuation { continuation in
            let request = VNRecognizeTextRequest { request, _ in
                let observations = request.results as? [VNRecognizedTextObservation] ?? []
                let text = observations.compactMap { $0.topCandidates(1).first?.string }.joined(separator: "\n")
                continuation.resume(returning: text)
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(returning: "")
            }
        }
    }

    // MARK: - Field extraction

    private func extractCost(from text: String) -> Double? {
        // Match common currency patterns: $12.34, $1,234.56, 12.34 USD, EUR 12,34
        let patterns = [
            #"\$\s?[\d,]+\.?\d{0,2}"#,
            #"[\d,]+\.\d{2}\s?(USD|CAD|EUR|GBP)"#,
            #"(USD|CAD|EUR|GBP)\s?[\d,]+\.?\d{0,2}"#,
            #"(?i)total[:\s]+\$?[\d,]+\.?\d{0,2}"#
        ]

        for pattern in patterns {
            if let match = text.range(of: pattern, options: .regularExpression) {
                let matched = String(text[match])
                let digits = matched.replacingOccurrences(of: "[^0-9.]", with: "", options: .regularExpression)
                if let value = Double(digits), value > 0 {
                    return value
                }
            }
        }
        return nil
    }

    private func extractDate(from text: String) -> Date? {
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.date.rawValue)
        let range = NSRange(text.startIndex..., in: text)
        let matches = detector?.matches(in: text, options: [], range: range) ?? []

        // Return the most recent date found that isn't in the future
        let now = Date()
        let dates = matches.compactMap(\.date).filter { $0 <= now }
        return dates.max()
    }

    private func extractVendor(from text: String) -> String? {
        // Heuristic: first non-empty line that isn't a date or number
        let lines = text.components(separatedBy: .newlines)
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { continue }
            if trimmed.allSatisfy({ $0.isNumber || $0 == "/" || $0 == "-" || $0 == "." || $0 == "," || $0 == " " }) { continue }
            if trimmed.count < 3 || trimmed.count > 60 { continue }
            return trimmed
        }
        return nil
    }
}
