import UIKit
import AVFoundation
import ATFOpenAdSDK

// 只有渠道未提供 mediaView 且返回了视频地址时才需要自行播放并上报。
final class FeedVideoRenderView: UIView {
    override class var layerClass: AnyClass { AVPlayerLayer.self }
    private let player: AVPlayer
    private let duration: TimeInterval
    private let reporter: UnifiedAdVideoReporter?
    private var started = false
    private var paused = false
    private var finished = false
    private var playback: NSKeyValueObservation?
    private var status: NSKeyValueObservation?

    init(url: URL, duration: Int, reporter: UnifiedAdVideoReporter?) {
        player = AVPlayer(url: url)
        self.duration = TimeInterval(duration)
        self.reporter = reporter
        super.init(frame: .zero)
        player.isMuted = true
        (layer as? AVPlayerLayer)?.player = player
        NotificationCenter.default.addObserver(self, selector: #selector(didFinish),
            name: .AVPlayerItemDidPlayToEndTime, object: player.currentItem)
        playback = player.observe(\.timeControlStatus) { [weak self] _, _ in
            Task { @MainActor in self?.reportPlayback() }
        }
        status = player.currentItem?.observe(\.status, options: [.initial, .new]) { [weak self] _, _ in
            Task { @MainActor in self?.reportError() }
        }
    }

    required init?(coder: NSCoder) { nil }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil {
            player.pause()
            if started && !finished && !paused {
                paused = true
                reporter?.didPauseVideoWithCurrentDuration?(player.currentTime().seconds)
            }
        } else if !finished {
            player.play()
        }
    }

    private func reportPlayback() {
        guard !finished else { return }
        if player.timeControlStatus == .playing {
            if !started {
                reporter?.didStartPlayVideoWithVideoDuration?(duration)
                started = true
            } else if paused {
                reporter?.didResumeVideoWithCurrentDuration?(player.currentTime().seconds)
            }
            paused = false
        }
    }

    private func reportError() {
        guard !finished, let item = player.currentItem, item.status == .failed, let error = item.error else { return }
        finished = true
        reporter?.didPlayFailedWithCurrentDuratin?(player.currentTime().seconds, error: error as NSError)
    }

    @objc private func didFinish() {
        finished = true
        reporter?.didFinishPlayingVideoatTime?(player.currentTime().seconds)
    }
}
