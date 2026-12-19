import AVFoundation
import Foundation

/// Compresses large uploaded videos into compact MP4 clips so they fit cleanly
/// inside cross-process Keychain storage when the host app has no App Group.
public enum THLTVTopShelfVideoTranscoder {
    /// Compresses `sourceURL` when it exceeds `maxBytes`, delivering the ready-to-save MP4 URL.
    public static func prepareCompactVideoIfNeeded(
        sourceURL: URL,
        maxBytes: Int = 3 * 1024 * 1024,
        completion: @escaping (_ resultURL: URL, _ cleanupTempURL: URL?) -> Void
    ) {
        let size = (try? FileManager.default.attributesOfItem(atPath: sourceURL.path)[.size] as? Int) ?? 0
        guard size > maxBytes else {
            completion(sourceURL, nil)
            return
        }

        let asset = AVURLAsset(url: sourceURL)
        let preset = AVAssetExportSession.exportPresets(compatibleWith: asset).contains(AVAssetExportPreset1280x720)
            ? AVAssetExportPreset1280x720
            : AVAssetExportPresetMediumQuality

        guard let exporter = AVAssetExportSession(asset: asset, presetName: preset) else {
            completion(sourceURL, nil)
            return
        }

        let outURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("thl_compact_\(UUID().uuidString).mp4")
        exporter.outputURL = outURL
        exporter.outputFileType = .mp4
        exporter.shouldOptimizeForNetworkUse = true

        let durationSeconds = CMTimeGetSeconds(asset.duration)
        if durationSeconds.isFinite && durationSeconds > 15.0 {
            exporter.timeRange = CMTimeRange(
                start: .zero,
                duration: CMTime(seconds: 15.0, preferredTimescale: 600)
            )
        }

        exporter.exportAsynchronously {
            if exporter.status == .completed,
               FileManager.default.fileExists(atPath: outURL.path) {
                completion(outURL, outURL)
            } else {
                try? FileManager.default.removeItem(at: outURL)
                completion(sourceURL, nil)
            }
        }
    }
}
