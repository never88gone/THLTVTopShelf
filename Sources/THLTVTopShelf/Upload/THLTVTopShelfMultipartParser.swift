import Foundation

/// Parses `multipart/form-data` HTTP bodies to extract text fields and uploaded file payloads.
public enum THLTVTopShelfMultipartParser {
    public struct ParsedPayload {
        public let fields: [String: String]
        public let fileDataRange: Range<Int>?
        public let fileName: String?
        public let contentType: String?
    }

    /// Extracts boundary string from a `Content-Type` HTTP header value.
    public static func extractBoundary(from contentTypeHeader: String) -> String? {
        for segment in contentTypeHeader.components(separatedBy: ";") {
            let trimmed = segment.trimmingCharacters(in: .whitespaces)
            if trimmed.lowercased().hasPrefix("boundary=") {
                var value = String(trimmed.dropFirst("boundary=".count))
                if value.hasPrefix("\"") && value.hasSuffix("\"") && value.count >= 2 {
                    value = String(value.dropFirst().dropLast())
                }
                return value.isEmpty ? nil : value
            }
        }
        return nil
    }

    /// Parses a memory-mapped HTTP multipart body without copying large uploaded video binaries.
    public static func parse(body: Data, boundary: String) -> ParsedPayload? {
        let delimiter = Data("--\(boundary)".utf8)
        let headerSeparator = Data("\r\n\r\n".utf8)
        let crlf = Data("\r\n".utf8)

        var fields: [String: String] = [:]
        var fileRange: Range<Int>?
        var uploadedFileName: String?
        var uploadedContentType: String?

        var searchStart = body.startIndex
        while let boundaryRange = body.range(of: delimiter, options: [], in: searchStart..<body.endIndex) {
            let afterDelimiter = boundaryRange.upperBound
            if afterDelimiter + 2 <= body.endIndex,
               body[afterDelimiter..<(afterDelimiter + 2)] == Data("--".utf8) {
                break
            }

            var partStart = afterDelimiter
            if partStart + 2 <= body.endIndex, body[partStart..<(partStart + 2)] == crlf {
                partStart += 2
            }

            guard let headerEndRange = body.range(of: headerSeparator, options: [], in: partStart..<body.endIndex) else {
                break
            }

            let partHeaderData = body[partStart..<headerEndRange.lowerBound]
            let partHeader = String(data: partHeaderData, encoding: .utf8) ?? ""
            let partContentStart = headerEndRange.upperBound

            guard let nextBoundary = body.range(of: delimiter, options: [], in: partContentStart..<body.endIndex) else {
                break
            }

            var partContentEnd = nextBoundary.lowerBound
            if partContentEnd >= partContentStart + 2,
               body[(partContentEnd - 2)..<partContentEnd] == crlf {
                partContentEnd -= 2
            }

            let dispositionName = extractAttribute(named: "name", from: partHeader)
            let fileName = extractAttribute(named: "filename", from: partHeader)
            let partMime = extractPartContentType(from: partHeader)

            if let fileName, !fileName.isEmpty {
                fileRange = partContentStart..<partContentEnd
                uploadedFileName = (fileName as NSString).lastPathComponent
                uploadedContentType = partMime
            } else if let dispositionName, partContentEnd >= partContentStart {
                let valueData = body[partContentStart..<partContentEnd]
                if let value = String(data: valueData, encoding: .utf8) {
                    fields[dispositionName] = value.trimmingCharacters(in: .whitespacesAndNewlines)
                }
            }

            searchStart = nextBoundary.lowerBound
        }

        return ParsedPayload(
            fields: fields,
            fileDataRange: fileRange,
            fileName: uploadedFileName,
            contentType: uploadedContentType
        )
    }

    private static func extractAttribute(named attribute: String, from header: String) -> String? {
        let pattern = "\(attribute)=\"([^\"]*)\""
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }
        let nsHeader = header as NSString
        let range = NSRange(location: 0, length: nsHeader.length)
        guard let match = regex.firstMatch(in: header, options: [], range: range),
              match.numberOfRanges >= 2 else {
            return nil
        }
        return nsHeader.substring(with: match.range(at: 1))
    }

    private static func extractPartContentType(from header: String) -> String? {
        for line in header.components(separatedBy: "\r\n") {
            if line.lowercased().hasPrefix("content-type:") {
                return line.dropFirst("content-type:".count).trimmingCharacters(in: .whitespaces)
            }
        }
        return nil
    }
}
