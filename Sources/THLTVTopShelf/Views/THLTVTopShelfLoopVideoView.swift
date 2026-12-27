import AVFoundation
import UIKit

/// Lightweight silent looping video surface backed by `AVQueuePlayer` + `AVPlayerLooper`.
/// Automatically starts muted loop playback inside Top Shelf preview stages.
public final class THLTVTopShelfLoopVideoView: UIView {
    private var queuePlayer: AVQueuePlayer?
    private var playerLooper: AVPlayerLooper?
    private var currentURL: URL?

    public override class var layerClass: AnyClass {
        AVPlayerLayer.self
    }

    private var playerLayer: AVPlayerLayer? {
        layer as? AVPlayerLayer
    }

    public override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
        playerLayer?.videoGravity = .resizeAspectFill
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        stop()
    }

    /// Configures muted seamless loop playback for the given video URL and content gravity.
    public func play(url: URL, videoGravity: AVLayerVideoGravity = .resizeAspectFill) {
        playerLayer?.videoGravity = videoGravity
        if currentURL == url, queuePlayer != nil {
            queuePlayer?.play()
            return
        }

        stop()
        currentURL = url

        let item = AVPlayerItem(url: url)
        let queue = AVQueuePlayer()
        queue.isMuted = true
        queue.actionAtItemEnd = .none
        queue.automaticallyWaitsToMinimizeStalling = false

        let looper = AVPlayerLooper(player: queue, templateItem: item)
        self.queuePlayer = queue
        self.playerLooper = looper
        playerLayer?.player = queue
        queue.play()
    }

    /// Stops playback and detaches the looper/player resources.
    public func stop() {
        queuePlayer?.pause()
        playerLooper?.disableLooping()
        playerLooper = nil
        playerLayer?.player = nil
        queuePlayer = nil
        currentURL = nil
    }
}
