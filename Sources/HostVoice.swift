import Foundation
import AVFoundation

final class HostVoice {
    private let synth = AVSpeechSynthesizer()
    private var categoryPicker: NonRepeatingPicker
    private var revealPicker: NonRepeatingPicker
    private var trashPicker: NonRepeatingPicker

    private let categoryLines = [
        "Next category — %@. First to shout it wins it.",
        "Lock in. This round is %@. Loudest correct answer takes it.",
        "Here we go — %@. No hesitation, just shout.",
    ]
    private let revealLines = [
        "That was %@ by %@, %d.",
        "The answer — %@, %@, dropped in %d.",
        "It was %@ by %@. %d. Write it down.",
    ]
    private let trashWithWinner = [
        "%@ takes it. Everybody else, embarrassing.",
        "Point to %@. The rest of you, do better.",
        "%@ cooking. Somebody stop him.",
    ]
    private let trashNobody = [
        "Nobody? Tragic. Zero points, all shame.",
        "Swing and a miss from everyone. Painful.",
        "That's a whiff from the whole car. Moving on.",
    ]

    init() {
        categoryPicker = NonRepeatingPicker(count: categoryLines.count)
        revealPicker = NonRepeatingPicker(count: revealLines.count)
        trashPicker = NonRepeatingPicker(count: max(trashWithWinner.count, trashNobody.count))
    }

    func categoryCall(_ category: String) -> String {
        String(format: categoryLines[categoryPicker.next()], category)
    }

    func reveal(_ song: Song) -> String {
        String(format: revealLines[revealPicker.next()], song.title, song.artist, song.year)
    }

    func trashTalk(winnerName: String?) -> String {
        let idx = trashPicker.next()
        if let name = winnerName {
            return String(format: trashWithWinner[idx % trashWithWinner.count], name)
        } else {
            return trashNobody[idx % trashNobody.count]
        }
    }

    func crowning(_ name: String) -> String {
        "Game over. Your Aux War champion is \(name). Bow down."
    }

    func say(_ text: String) {
        let u = AVSpeechUtterance(string: text)
        u.rate = 0.52
        u.pitchMultiplier = 1.05
        u.voice = AVSpeechSynthesisVoice(language: "en-US")
        synth.speak(u)
    }
}
