import Darwin
import Foundation
import Network

/// Lightweight LAN HTTP server allowing phones/computers to upload Top Shelf images, videos, and URLs.
public final class THLTVTopShelfUploadServer {
    public var onImageUploaded: ((_ data: Data, _ fileName: String?, _ title: String) -> THLTVTopShelfItem?)?
    public var onVideoUploaded: ((_ tempFileURL: URL, _ fileName: String?, _ title: String) -> THLTVTopShelfItem?)?
    public var onRemoteURLSubmitted: ((_ kind: THLTVTopShelfMediaKind, _ mediaURL: String, _ posterURL: String?, _ title: String) -> THLTVTopShelfItem?)?
    public var onDebugRequested: (() -> String)?

    public private(set) var port: UInt16 = 0
    public var serverURLString: String? {
        guard port > 0, let ip = Self.localWiFiIPAddress() else { return nil }
        return "http://\(ip):\(port)"
    }

    private let appName: String
    private let supportsLocalFiles: Bool
    private let preferredPort: UInt16
    private let queue = DispatchQueue(label: "com.thl.tvtopshelf.uploadserver")
    private var listener: NWListener?

    public init(appName: String, supportsLocalFiles: Bool, preferredPort: UInt16 = 48292) {
        self.appName = appName
        self.supportsLocalFiles = supportsLocalFiles
        self.preferredPort = preferredPort
    }

    deinit {
        stop()
    }

    /// Starts the HTTP upload server on the preferred LAN port (falling back to any port if busy).
    @discardableResult
    public func start() -> String? {
        stop()
        if let bound = startListener(port: NWEndpoint.Port(rawValue: preferredPort) ?? .any) {
            return bound
        }
        return startListener(port: .any)
    }

    private func startListener(port targetPort: NWEndpoint.Port) -> String? {
        let parameters = NWParameters.tcp
        parameters.allowLocalEndpointReuse = true
        guard let nwListener = try? NWListener(using: parameters, on: targetPort) else {
            return nil
        }

        let semaphore = DispatchSemaphore(value: 0)
        var boundPort: UInt16 = 0
        nwListener.stateUpdateHandler = { state in
            switch state {
            case .ready:
                boundPort = nwListener.port?.rawValue ?? 0
                semaphore.signal()
            case .failed, .cancelled:
                semaphore.signal()
            default:
                break
            }
        }
        nwListener.newConnectionHandler = { [weak self] connection in
            self?.handleConnection(connection)
        }
        nwListener.start(queue: queue)
        _ = semaphore.wait(timeout: .now() + 3.0)
        if boundPort == 0, let actualPort = nwListener.port?.rawValue, actualPort > 0 {
            boundPort = actualPort
        }
        guard boundPort > 0 else {
            nwListener.cancel()
            return nil
        }
        listener = nwListener
        port = boundPort
        return serverURLString
    }

    /// Stops the HTTP upload server.
    public func stop() {
        listener?.cancel()
        listener = nil
        port = 0
    }

    private func handleConnection(_ connection: NWConnection) {
        connection.start(queue: queue)
        receiveHeaders(connection: connection, buffer: Data())
    }

    private func receiveHeaders(connection: NWConnection, buffer: Data) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 65_536) { [weak self] data, _, isComplete, error in
            guard let self else { return }
            var current = buffer
            if let data { current.append(data) }

            let separator = Data("\r\n\r\n".utf8)
            if let headerRange = current.range(of: separator) {
                let headerData = current[..<headerRange.lowerBound]
                let headerString = String(data: headerData, encoding: .utf8) ?? ""
                let contentLength = self.extractContentLength(from: headerString)
                let initialBody = Data(current[headerRange.upperBound...])
                self.receiveBodyToTempFile(
                    connection: connection,
                    headerString: headerString,
                    contentLength: contentLength,
                    initialBody: initialBody
                )
                return
            }

            if isComplete || error != nil || current.count > 65_536 {
                connection.cancel()
                return
            }
            self.receiveHeaders(connection: connection, buffer: current)
        }
    }

    private func receiveBodyToTempFile(
        connection: NWConnection,
        headerString: String,
        contentLength: Int,
        initialBody: Data
    ) {
        if contentLength == 0 {
            handleCompletedRequest(headerString: headerString, bodyFileURL: nil, connection: connection)
            return
        }

        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("thl_upload_\(UUID().uuidString).bin")
        FileManager.default.createFile(atPath: tempURL.path, contents: nil)
        guard let fileHandle = try? FileHandle(forWritingTo: tempURL) else {
            sendJSON(status: "500 Internal Server Error", ok: false, message: "无法创建临时缓存文件", connection: connection)
            return
        }

        do {
            try fileHandle.write(contentsOf: initialBody)
        } catch {
            try? fileHandle.close()
            try? FileManager.default.removeItem(at: tempURL)
            sendJSON(status: "500 Internal Server Error", ok: false, message: "写入上传缓存失败", connection: connection)
            return
        }

        if initialBody.count >= contentLength {
            try? fileHandle.close()
            handleCompletedRequest(headerString: headerString, bodyFileURL: tempURL, connection: connection)
            return
        }

        streamRemainingBody(
            connection: connection,
            headerString: headerString,
            contentLength: contentLength,
            receivedBytes: initialBody.count,
            fileHandle: fileHandle,
            tempURL: tempURL
        )
    }

    private func streamRemainingBody(
        connection: NWConnection,
        headerString: String,
        contentLength: Int,
        receivedBytes: Int,
        fileHandle: FileHandle,
        tempURL: URL
    ) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 262_144) { [weak self] data, _, isComplete, error in
            guard let self else { return }
            var total = receivedBytes
            if let data, !data.isEmpty {
                do {
                    try fileHandle.write(contentsOf: data)
                    total += data.count
                } catch {
                    try? fileHandle.close()
                    try? FileManager.default.removeItem(at: tempURL)
                    self.sendJSON(status: "500 Internal Server Error", ok: false, message: "保存文件分片失败", connection: connection)
                    return
                }
            }

            if total >= contentLength || isComplete || error != nil {
                try? fileHandle.close()
                self.handleCompletedRequest(headerString: headerString, bodyFileURL: tempURL, connection: connection)
                return
            }

            self.streamRemainingBody(
                connection: connection,
                headerString: headerString,
                contentLength: contentLength,
                receivedBytes: total,
                fileHandle: fileHandle,
                tempURL: tempURL
            )
        }
    }

    private func handleCompletedRequest(headerString: String, bodyFileURL: URL?, connection: NWConnection) {
        defer {
            if let bodyFileURL {
                try? FileManager.default.removeItem(at: bodyFileURL)
            }
        }

        let lines = headerString.components(separatedBy: "\r\n")
        let requestParts = (lines.first ?? "").components(separatedBy: " ")
        let method = requestParts.first ?? "GET"
        let path = requestParts.dropFirst().first ?? "/"

        if method == "GET" && path == "/debug" {
            let info = onDebugRequested?() ?? "no debug handler"
            sendResponse(status: "200 OK", contentType: "text/plain; charset=utf-8", body: Data(info.utf8), connection: connection)
            return
        }

        if method == "GET" && path == "/" {
            let html = THLTVTopShelfUploadHTMLPage.render(appName: appName, supportsLocalFiles: supportsLocalFiles)
            sendResponse(status: "200 OK", contentType: "text/html; charset=utf-8", body: Data(html.utf8), connection: connection)
            return
        }

        guard method == "POST", let bodyFileURL,
              let mappedBody = try? Data(contentsOf: bodyFileURL, options: .mappedIfSafe) else {
            sendJSON(status: "400 Bad Request", ok: false, message: "请求格式不支持", connection: connection)
            return
        }

        if path == "/upload/url" {
            handleRemoteURLPost(body: mappedBody, connection: connection)
            return
        }

        guard let contentType = extractHeader(named: "Content-Type", from: headerString),
              let boundary = THLTVTopShelfMultipartParser.extractBoundary(from: contentType),
              let parsed = THLTVTopShelfMultipartParser.parse(body: mappedBody, boundary: boundary),
              let fileRange = parsed.fileDataRange else {
            sendJSON(status: "400 Bad Request", ok: false, message: "未解析到上传文件", connection: connection)
            return
        }

        let title = parsed.fields["title"] ?? ""
        if path == "/upload/image" {
            let imageData = Data(mappedBody[fileRange])
            DispatchQueue.main.async { [weak self] in
                let saved = self?.onImageUploaded?(imageData, parsed.fileName, title)
                let ok = saved != nil
                let msg = ok ? "图片上传成功，已在 TV 端加入媒体库！" : "图片解析或保存失败"
                self?.sendJSON(status: ok ? "200 OK" : "422 Unprocessable Entity", ok: ok, message: msg, connection: connection)
            }
            return
        }

        if path == "/upload/video" {
            let videoTempURL = FileManager.default.temporaryDirectory
                .appendingPathComponent("thl_video_\(UUID().uuidString).mp4")
            do {
                try Data(mappedBody[fileRange]).write(to: videoTempURL, options: .atomic)
            } catch {
                sendJSON(status: "500 Internal Server Error", ok: false, message: "视频写入失败", connection: connection)
                return
            }

            let saveBlock: (_ finalURL: URL, _ extraCleanup: URL?) -> Void = { [weak self] finalURL, extraCleanup in
                DispatchQueue.main.async {
                    defer {
                        try? FileManager.default.removeItem(at: videoTempURL)
                        if let extraCleanup {
                            try? FileManager.default.removeItem(at: extraCleanup)
                        }
                    }
                    let saved = self?.onVideoUploaded?(finalURL, parsed.fileName, title)
                    let ok = saved != nil
                    let msg = ok ? "视频上传成功，已生成封面并加入轮播媒体库！" : "视频保存失败（请尝试 8MB 内 MP4 视频或改用视频链接）"
                    self?.sendJSON(status: ok ? "200 OK" : "422 Unprocessable Entity", ok: ok, message: msg, connection: connection)
                }
            }

            if supportsLocalFiles {
                saveBlock(videoTempURL, nil)
            } else {
                THLTVTopShelfVideoTranscoder.prepareCompactVideoIfNeeded(sourceURL: videoTempURL) { finalURL, cleanupURL in
                    saveBlock(finalURL, cleanupURL)
                }
            }
            return
        }

        sendJSON(status: "404 Not Found", ok: false, message: "未知接口", connection: connection)
    }

    private func handleRemoteURLPost(body: Data, connection: NWConnection) {
        guard let json = try? JSONSerialization.jsonObject(with: body) as? [String: String],
              let mediaURL = json["mediaURL"], !mediaURL.isEmpty else {
            sendJSON(status: "400 Bad Request", ok: false, message: "缺少有效的媒体 URL", connection: connection)
            return
        }
        let kind: THLTVTopShelfMediaKind = (json["kind"] == "video") ? .video : .image
        let title = json["title"] ?? ""
        let posterURL = json["posterURL"]

        DispatchQueue.main.async { [weak self] in
            let saved = self?.onRemoteURLSubmitted?(kind, mediaURL, posterURL, title)
            let ok = saved != nil
            let msg = ok ? "链接已成功添加到 TV 媒体库！" : "请输入有效的 HTTP/HTTPS 链接"
            self?.sendJSON(status: ok ? "200 OK" : "422 Unprocessable Entity", ok: ok, message: msg, connection: connection)
        }
    }

    private func extractContentLength(from header: String) -> Int {
        guard let raw = extractHeader(named: "Content-Length", from: header) else { return 0 }
        return Int(raw) ?? 0
    }

    private func extractHeader(named target: String, from header: String) -> String? {
        let lowerTarget = target.lowercased() + ":"
        for line in header.components(separatedBy: "\r\n") {
            if line.lowercased().hasPrefix(lowerTarget) {
                return line.dropFirst(lowerTarget.count).trimmingCharacters(in: .whitespaces)
            }
        }
        return nil
    }

    private func sendJSON(status: String, ok: Bool, message: String, connection: NWConnection) {
        let payload: [String: Any] = ["ok": ok, "message": message]
        let body = (try? JSONSerialization.data(withJSONObject: payload)) ?? Data("{\"ok\":false}".utf8)
        sendResponse(status: status, contentType: "application/json; charset=utf-8", body: body, connection: connection)
    }

    private func sendResponse(status: String, contentType: String, body: Data, connection: NWConnection) {
        let header = "HTTP/1.1 \(status)\r\nContent-Type: \(contentType)\r\nContent-Length: \(body.count)\r\nConnection: close\r\n\r\n"
        var response = Data(header.utf8)
        response.append(body)
        connection.send(content: response, completion: .contentProcessed { _ in
            connection.cancel()
        })
    }

    /// Returns the active local Wi-Fi or Ethernet IPv4 address for LAN QR sharing.
    public static func localWiFiIPAddress() -> String? {
        var ifaddr: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&ifaddr) == 0, let firstAddr = ifaddr else { return nil }
        defer { freeifaddrs(ifaddr) }

        var fallbackIP: String?
        var ptr: UnsafeMutablePointer<ifaddrs>? = firstAddr
        while let current = ptr {
            let interface = current.pointee
            if let addr = interface.ifa_addr, addr.pointee.sa_family == UInt8(AF_INET) {
                let name = String(cString: interface.ifa_name)
                var hostname = [CChar](repeating: 0, count: Int(NI_MAXHOST))
                let len = socklen_t(addr.pointee.sa_len)
                if getnameinfo(addr, len, &hostname, socklen_t(hostname.count), nil, 0, NI_NUMERICHOST) == 0 {
                    let ip = String(cString: hostname)
                    if ip != "127.0.0.1" {
                        if name == "en0" || name == "en1" {
                            return ip
                        }
                        if fallbackIP == nil {
                            fallbackIP = ip
                        }
                    }
                }
            }
            ptr = interface.ifa_next
        }
        return fallbackIP
    }
}
