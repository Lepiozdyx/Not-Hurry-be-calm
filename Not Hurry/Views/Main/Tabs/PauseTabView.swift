import SwiftUI
import UIKit

struct PauseTabView: View {
    @EnvironmentObject private var journalStore: JournalEntriesStore
    @StateObject private var pauseVM = PauseTrainerViewModel()

    var body: some View {
        Group {
            switch pauseVM.step {
            case .situation:
                PauseSituationStepView(viewModel: pauseVM)
                    .padding(.horizontal, screenHeight * 0.024)
                    .padding(.top, screenHeight * 0.012)
                    .padding(.bottom, screenHeight * 0.028)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .transition(
                        .asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 1.01)),
                            removal: .opacity.combined(with: .scale(scale: 0.98))
                        )
                    )

            case .breathing:
                PauseBreathingExerciseView(viewModel: pauseVM)
                    .padding(.horizontal, screenHeight * 0.024)
                    .transition(
                        .asymmetric(
                            insertion: .opacity.combined(with: .scale(scale: 1.012)),
                            removal: .opacity.combined(with: .scale(scale: 0.98))
                        )
                    )

            case .reflection:
                PauseReflectionStepView(viewModel: pauseVM) {
                    pauseVM.completeReflection(journalStore: journalStore)
                }
                .padding(.horizontal, screenHeight * 0.024)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .transition(
                    .asymmetric(
                        insertion: .opacity.combined(with: .scale(scale: 1.012)),
                        removal: .opacity
                    )
                )

            case .reward:
                PauseRewardStepView {
                    pauseVM.finishRewardFlow()
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.85), value: pauseVM.step)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onDisappear {
            pauseVM.cancelIfLeavingBreathing()
        }
    }
}

#Preview {
    ZStack {
        Image("appBG")
            .resizable()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

        PauseTabView()
            .environmentObject(JournalEntriesStore(usePersistentStorage: false))
    }
}
