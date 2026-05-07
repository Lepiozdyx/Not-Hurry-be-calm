import Combine
import Foundation
import SwiftUI

enum PauseBreathingHapticMoment: Equatable {
    case inhaleStart
    case holdStart
    case exhaleStart
    case cycleEnd
}

@MainActor
final class PauseTrainerViewModel: ObservableObject {
    enum Step: Equatable {
        case situation
        case breathing
        case reflection
        case reward
    }

    enum BreathPhase: Equatable {
        case inhale
        case hold
        case exhale

        var circleLabel: String {
            switch self {
            case .inhale: "Breathe In"
            case .hold: "Hold"
            case .exhale: "Breathe Out"
            }
        }
    }

    @Published private(set) var step: Step = .situation
    @Published var situationText = ""
    @Published var reflectionThought = ""
    @Published private(set) var breathPhase: BreathPhase = .inhale
    @Published private(set) var circleScale: CGFloat = 0.68

    @Published private(set) var breathingHapticPulseID: UInt64 = 0
    @Published private(set) var breathingHapticMoment: PauseBreathingHapticMoment?

    private var breathingTask: Task<Void, Never>?

    private func emitBreathingHaptic(_ moment: PauseBreathingHapticMoment) {
        breathingHapticMoment = moment
        breathingHapticPulseID &+= 1
    }

    func startExercise() {
        cancelBreathingTask()
        breathPhase = .inhale
        circleScale = 0.68
        withAnimation(.easeInOut(duration: 0.85)) {
            step = .breathing
        }
        breathingTask = Task { await runBreathingSequence() }
    }

    func cancelBreathingTask() {
        breathingTask?.cancel()
        breathingTask = nil
    }

    func cancelIfLeavingBreathing() {
        cancelBreathingTask()
        guard step == .breathing else { return }
        circleScale = 0.68
        breathPhase = .inhale
        withAnimation(.easeInOut(duration: 0.85)) {
            step = .situation
        }
    }

    func completeReflection(journalStore: JournalEntriesStore) {
        let situation = situationText.trimmingCharacters(in: .whitespacesAndNewlines)
        let thought = reflectionThought.trimmingCharacters(in: .whitespacesAndNewlines)
        let what = situation.isEmpty ? "Mindfulness pause" : situation
        journalStore.incrementCalmPoints()
        journalStore.addEntry(
            kind: .pause,
            dayStart: Date(),
            whatHappened: what,
            trigger: "Breathing pause",
            outcomeGain: thought,
            outcomeLoss: ""
        )
        withAnimation(.easeInOut(duration: 0.85)) {
            step = .reward
        }
    }

    func finishRewardFlow() {
        situationText = ""
        reflectionThought = ""
        withAnimation(.easeInOut(duration: 0.85)) {
            step = .situation
        }
        circleScale = 0.68
        breathPhase = .inhale
    }

    private func runBreathingSequence() async {
        emitBreathingHaptic(.inhaleStart)
        withAnimation(.linear(duration: 4)) {
            circleScale = 1.0
        }

        try? await Task.sleep(for: .seconds(4))
        guard !Task.isCancelled else { return }

        emitBreathingHaptic(.holdStart)
        withAnimation(.easeInOut(duration: 0.55)) {
            breathPhase = .hold
        }

        try? await Task.sleep(for: .seconds(4))
        guard !Task.isCancelled else { return }

        emitBreathingHaptic(.exhaleStart)
        withAnimation(.easeInOut(duration: 0.55)) {
            breathPhase = .exhale
        }

        withAnimation(.linear(duration: 4)) {
            circleScale = 0.68
        }

        try? await Task.sleep(for: .seconds(4))
        guard !Task.isCancelled else { return }

        emitBreathingHaptic(.cycleEnd)

        try? await Task.sleep(for: .milliseconds(420))
        guard !Task.isCancelled else { return }

        withAnimation(.easeInOut(duration: 0.85)) {
            step = .reflection
        }
    }
}
