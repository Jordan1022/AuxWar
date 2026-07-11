import Foundation
import AVFoundation
import AudioToolbox

enum SFX { case airhorn, buzzer, applause }

final class AudioPlayer: NSObject, AVAudioPlayerDelegate {
    private var player: AVAudioPlayer?
    private var cutoff: DispatchWorkItem?
    private var onFinish: (() -> Void)?

    func configureSession() {
        let s = AVAudioSession.sharedInstance()
        // .playback so audio routes to the car and keeps playing; not mixing so it takes the stage.
        try? s.setCategory(.playback, mode: .default, options: [])
        try? s.setActive(true)
    }

    /// Plays the first `seconds` of the clip, then stops and calls `onFinish`.
    func play(fileURL: URL, seconds: Double, onFinish: (() -> Void)? = nil) {
        stop()
        self.onFinish = onFinish
        do {
            let p = try AVAudioPlayer(contentsOf: fileURL)
            p.delegate = self
            p.prepareToPlay()
            p.play()
            player = p
            let work = DispatchWorkItem { [weak self] in self?.finishEarly() }
            cutoff = work
            DispatchQueue.main.asyncAfter(deadline: .now() + seconds, execute: work)
        } catch {
            onFinish?()
        }
    }

    private func finishEarly() {
        player?.stop()
        player = nil
        let cb = onFinish; onFinish = nil
        cb?()
    }

    func stop() {
        cutoff?.cancel(); cutoff = nil
        player?.stop(); player = nil
        onFinish = nil
    }

    func playSFX(_ sfx: SFX) {
        // System sound IDs: 1005-ish are short alerts. These are placeholders that need no bundled assets.
        let id: SystemSoundID
        switch sfx {
        case .airhorn: id = 1005
        case .buzzer: id = 1053
        case .applause: id = 1025
        }
        AudioServicesPlaySystemSound(id)
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        // Only fires if the clip is shorter than the cutoff.
        cutoff?.cancel(); cutoff = nil
        let cb = onFinish; onFinish = nil
        cb?()
    }
}
