import Foundation
import Vision

/// Extracts raw text lines from receipt image data using Apple's `Vision` framework.
public struct ReceiptOCRService: Sendable {
    public init() {}

    /// Recognizes text lines from image `Data` on-device.
    public func recognizeText(from imageData: Data) async throws -> [String] {
        try await Task.detached(priority: .userInitiated) {
            let request = VNRecognizeTextRequest()
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true

            let handler = VNImageRequestHandler(data: imageData, options: [:])
            try handler.perform([request])

            let observations = request.results ?? []
            return observations.compactMap { $0.topCandidates(1).first?.string }
        }.value
    }
}
