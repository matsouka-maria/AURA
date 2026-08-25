import PDFKit
import Foundation

/// Thin wrapper around PDFKit for pulling text out of uploaded course PDFs.
struct PDFDocumentWrapper {
    private let document: PDFDocument

    init?(url: URL) {
        // Required for sandboxed macOS apps reading user-picked files (fileImporter URLs
        // are outside the app's sandbox until you explicitly start accessing them).
        let didStartAccess = url.startAccessingSecurityScopedResource()
        defer { if didStartAccess { url.stopAccessingSecurityScopedResource() } }

        guard let doc = PDFDocument(url: url) else { return nil }
        self.document = doc
    }

    func extractedText(maxPages: Int = 3) -> String {
        var text = ""
        let pageCount = min(document.pageCount, maxPages)
        for i in 0..<pageCount {
            if let page = document.page(at: i), let pageText = page.string {
                text += pageText + "\n"
            }
        }
        return text
    }
}
