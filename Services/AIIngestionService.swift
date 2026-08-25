import Foundation
import ZIPFoundation // SPM package: https://github.com/weichsel/ZIPFoundation

struct IngestionResult {
    let originalFileName: String
    let suggestedTitle: String
    let databaseType: CourseDatabaseType
}

/// Handles unzipping/reading uploaded material and classifying it into
/// Chapters / Exercises / Textbooks / Problem Sets using the Anthropic API.
final class AIIngestionService {
    static let shared = AIIngestionService()

    // Set this via secure config / keychain — never hardcode in shipped app.
    private let apiKey = ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"] ?? ""

    enum IngestionError: LocalizedError {
        case missingAPIKey
        var errorDescription: String? {
            switch self {
            case .missingAPIKey:
                return "ANTHROPIC_API_KEY is not set. Add it in Xcode: Product > Scheme > Edit Scheme > Run > Arguments > Environment Variables."
            }
        }
    }

    func ingest(fileURLs: [URL]) async throws -> [IngestionResult] {
        guard !apiKey.isEmpty else { throw IngestionError.missingAPIKey }

        var flatFiles: [URL] = []

        for url in fileURLs {
            if url.pathExtension.lowercased() == "zip" {
                flatFiles.append(contentsOf: try unzip(url))
            } else {
                flatFiles.append(url)
            }
        }

        var results: [IngestionResult] = []
        for file in flatFiles {
            let classification = try await classify(fileURL: file)
            results.append(classification)
        }
        return results
    }

    private func unzip(_ url: URL) throws -> [URL] {
        let fm = FileManager.default
        let destination = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try fm.createDirectory(at: destination, withIntermediateDirectories: true)
        try fm.unzipItem(at: url, to: destination)
        return try fm.contentsOfDirectory(at: destination, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension.lowercased() == "pdf" }
    }

    /// Sends filename + extracted text snippet to Claude to classify into a database type.
    private func classify(fileURL: URL) async throws -> IngestionResult {
        let snippet = try extractTextSnippet(from: fileURL)

        let prompt = """
        Classify this university course document into exactly one category:
        Chapters, Exercises, Textbooks, or Problem Sets.
        Also suggest a short clean title for it.

        Filename: \(fileURL.lastPathComponent)
        Content snippet: \(snippet.prefix(1500))

        Respond ONLY with JSON: {"category": "...", "title": "..."}
        """

        var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: [
            "model": "claude-sonnet-4-6",
            "max_tokens": 300,
            "messages": [["role": "user", "content": prompt]]
        ])

        let (data, _) = try await URLSession.shared.data(for: request)
        let raw = try JSONDecoder().decode(ClaudeResponse.self, from: data)
        let text = raw.content.first(where: { $0.type == "text" })?.text ?? "{}"
        let cleaned = text.replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let parsed = try JSONDecoder().decode(ClassificationJSON.self, from: Data(cleaned.utf8))
        let dbType = CourseDatabaseType(rawValue: parsed.category) ?? .chapters

        return IngestionResult(
            originalFileName: fileURL.lastPathComponent,
            suggestedTitle: parsed.title,
            databaseType: dbType
        )
    }

    /// Basic text extraction from a PDF's first few pages for classification context.
    private func extractTextSnippet(from url: URL) throws -> String {
        guard let pdf = PDFDocumentWrapper(url: url) else { return "" }
        return pdf.extractedText(maxPages: 3)
    }
}

private struct ClassificationJSON: Codable {
    let category: String
    let title: String
}

private struct ClaudeResponse: Codable {
    struct Block: Codable { let type: String; let text: String? }
    let content: [Block]
}
