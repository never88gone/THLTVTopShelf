import Foundation
import Network

/// Lightweight loopback HTTP server run inside the Top Shelf Extension so `HeadBoard`
/// can fetch uploaded images and stream Range-requested videos stored in Keychain
/// even when the host app does not configure an App Group container.
public final class THLTVTopShelfExtensionMediaServer {
    public static let shared = THLTVTopShelfExtensionMediaServer()

    private let queue = DispatchQueue(label: "com.thl.tvtopshelf.extmediaserver")
    private var listener: NWListener?
    private var port: UInt16 = 0
    private var assets: [String: (data: Data, contentType: String)] = [:]
    private let lock = NSLock()
    public private(set) var lastStateDescription: String = "not_started"
    public private(set) var servedRequestCount: Int = 0
    public private(set) var lastServedSummary: String = "none"
    public var onRequestHit: ((String) -> Void)?

    private init() {}

    /// Registers binary media under a key and returns a `http://127.0.0.1:<port>/<key>` URL.
    public func registerMedia(
        data: Data,
        fileName: String,
        contentType: String
    ) -> URL? {
        guard ensureStarted(), port > 0 else { return nil }
        let safeName = fileName.replacingOccurrences(of: "[^A-Za-z0-9._-]", with: "_", options: .regularExpression)
        lock.lock()
        assets[safeName] = (data, contentType)
        lock.unlock()
        return URL(string: "http://127.0.0.1:\(port)/media/\(safeName)")
    }

    private func ensureStarted() -> Bool {
        lock.lock()
        let currentPort = port
        let hasListener = (listener != nil)
        lock.unlock()
        if hasListener && currentPort > 0 {
            return true
        }

        let params = NWParameters.tcp
        params.allowLocalEndpointReuse = true
        guard let nwListener = try? NWListener(using: params, on: .any) else {
            return false
        }

        let semaphore = DispatchSemaphore(value: 0)
        var boundPort: UInt16 = 0
        nwListener.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                boundPort = nwListener.port?.rawValue ?? 0
                self?.lock.lock()
                self?.lastStateDescription = "ready(port=\(boundPort))"
                self?.lock.unlock()
                semaphore.signal()
            case .failed(let err):
                self?.lock.lock()
                self?.lastStateDescription = "failed(\(err))"
                self?.lock.unlock()
                semaphore.signal()
            case .cancelled:
                self?.lock.lock()
                self?.lastStateDescription = "cancelled"
                self?.lock.unlock()
                semaphore.signal()
            default:
                break
            }
        }
        nwListener.newConnectionHandler = { [weak self] connection in
            self?.handleConnection(connection)
        }
        nwListener.start(queue: queue)
        _ = semaphore.wait(timeout: .now() + 2.0)
        if boundPort == 0, let p = nwListener.port?.rawValue, p > 0 {
            boundPort = p
        }
        guard boundPort > 0 else {
            nwListener.cancel()
            return false
        }

        lock.lock()
        listener = nwListener
        port = boundPort
        lock.unlock()
        return true
    }

    private func handleConnection(_ connection: NWConnection) {
        connection.start(queue: queue)
        connection.receive(minimumIncompleteLength: 1, maximumLength: 16_384) { [weak self] data, _, _, _ in
            guard let self else {
                connection.cancel()
                return
            }
            let requestText = String(data: data ?? Data(), encoding: .utf8) ?? ""
            self.respond(to: requestText, connection: connection)
        }
    }

    private func respond(to requestText: String, connection: NWConnection) {
        let lines = requestText.components(separatedBy: "\r\n")
        let parts = (lines.first ?? "").components(separatedBy: " ")
        let method = parts.first ?? "GET"
        let rawPath = parts.dropFirst().first ?? "/"
        let cleanPath = rawPath.components(separatedBy: "?").first ?? rawPath
        let prefix = "/media/"
        guard cleanPath.hasPrefix(prefix) else {
            sendSimple(status: "404 Not Found", connection: connection)
            return
        }
        let fileName = String(cleanPath.dropFirst(prefix.count))

        lock.lock()
        let entry = assets[fileName]
        servedRequestCount += 1
        let summary = "\(Date()): \(method) \(cleanPath) found=\(entry != nil) range=\(extractRangeHeader(from: lines) ?? "none")"
        lastServedSummary = summary
        let hitCallback = onRequestHit
        lock.unlock()
        hitCallback?(summary)

        guard let entry else {
            sendSimple(status: "404 Not Found", connection: connection)
            return
        }

        let totalCount = entry.data.count
        if method == "HEAD" {
            let header = [
                "HTTP/1.1 200 OK",
                "Content-Type: \(entry.contentType)",
                "Content-Length: \(totalCount)",
                "Accept-Ranges: bytes",
                "Connection: close",
                "",
                ""
            ].joined(separator: "\r\n")
            connection.send(content: Data(header.utf8), completion: .contentProcessed { _ in
                connection.cancel()
            })
            return
        }

        if let rangeHeader = extractRangeHeader(from: lines),
           let byteRange = parseByteRange(rangeHeader, totalLength: totalCount) {
            let slice = entry.data[byteRange]
            let header = [
                "HTTP/1.1 206 Partial Content",
                "Content-Type: \(entry.contentType)",
                "Content-Range: bytes \(byteRange.lowerBound)-\(byteRange.upperBound - 1)/\(totalCount)",
                "Content-Length: \(slice.count)",
                "Accept-Ranges: bytes",
                "Connection: close",
                "",
                ""
            ].joined(separator: "\r\n")
            var payload = Data(header.utf8)
            payload.append(slice)
            connection.send(content: payload, completion: .contentProcessed { _ in
                connection.cancel()
            })
            return
        }

        let header = [
            "HTTP/1.1 200 OK",
            "Content-Type: \(entry.contentType)",
            "Content-Length: \(totalCount)",
            "Accept-Ranges: bytes",
            "Cache-Control: max-age=3600",
            "Connection: close",
            "",
            ""
        ].joined(separator: "\r\n")
        var payload = Data(header.utf8)
        payload.append(entry.data)
        connection.send(content: payload, completion: .contentProcessed { _ in
            connection.cancel()
        })
    }

    private func extractRangeHeader(from lines: [String]) -> String? {
        for line in lines where line.lowercased().hasPrefix("range:") {
            return line.dropFirst("range:".count).trimmingCharacters(in: .whitespaces)
        }
        return nil
    }

    private func parseByteRange(_ header: String, totalLength: Int) -> Range<Int>? {
        guard totalLength > 0, header.lowercased().hasPrefix("bytes=") else { return nil }
        let spec = String(header.dropFirst("bytes=".count)).components(separatedBy: ",").first ?? ""
        let bounds = spec.components(separatedBy: "-")
        guard bounds.count == 2 else { return nil }
        let startStr = bounds[0].trimmingCharacters(in: .whitespaces)
        let endStr = bounds[1].trimmingCharacters(in: .whitespaces)

        guard let start = Int(startStr), start >= 0, start < totalLength else {
            return nil
        }
        let endInclusive: Int
        if let explicitEnd = Int(endStr), explicitEnd >= start {
            endInclusive = min(explicitEnd, totalLength - 1)
        } else {
            endInclusive = totalLength - 1
        }
        return start..<(endInclusive + 1)
    }

    private func sendSimple(status: String, connection: NWConnection) {
        let header = "HTTP/1.1 \(status)\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
        connection.send(content: Data(header.utf8), completion: .contentProcessed { _ in
            connection.cancel()
        })
    }
}
