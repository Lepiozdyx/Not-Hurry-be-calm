import SwiftUI

struct ProfileTabView: View {
    @EnvironmentObject private var journalStore: JournalEntriesStore

    @AppStorage("notHurry.breathingHapticsEnabled") private var breathingHapticsEnabled = true

    @State private var showAbout = false
    @State private var showClearConfirm = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: screenHeight * 0.024) {
                    Text("Profile")
                        .font(.custom("Georgia", size: screenHeight * 0.044))
                        .foregroundStyle(.white)
                        .padding(.top, screenHeight * 0.006)

                    ProfileAwarenessLevelCard(calmPoints: journalStore.calmPoints)

                    journalSection

                    settingsSection
                }
                .padding(.horizontal, screenHeight * 0.024)
                .padding(.bottom, screenHeight * 0.12)
            }
            .scrollIndicators(.hidden)
            .navigationBarHidden(true)
            .navigationDestination(isPresented: $showAbout) {
                ProfileAboutView()
            }
        }
        .alert("Clear all data?", isPresented: $showClearConfirm) {
            Button("Cancel", role: .cancel) {}
            Button("Clear", role: .destructive) {
                journalStore.clearAllData()
            }
        } message: {
            Text("This removes all journal entries and calm points from this device.")
        }
    }

    private var journalSection: some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.014) {
            sectionTitle(icon: "book.fill", title: "Journal")

            if journalStore.entries.isEmpty {
                Text("No entries yet.")
                    .font(.custom("Inter", size: screenHeight * 0.018))
                    .foregroundStyle(Color.white.opacity(0.45))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(screenHeight * 0.02)
                    .background(cardBackground)
            } else {
                ScrollView {
                    LazyVStack(spacing: screenHeight * 0.012) {
                        ForEach(journalStore.entries) { entry in
                            ProfileJournalEntryRow(entry: entry)
                        }
                    }
                }
                .frame(maxHeight: journalFiveEntriesViewportHeight)
                .scrollIndicators(.hidden)
            }
        }
    }

    /// Высота области журнала примерно под 5 карточек записей.
    private var journalFiveEntriesViewportHeight: CGFloat {
        let spacing = screenHeight * 0.012
        let row = journalEntryRowApproximateHeight
        return row * 5 + spacing * 4
    }

    private var journalEntryRowApproximateHeight: CGFloat {
        screenHeight * 0.092
    }

    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.014) {
            sectionTitle(icon: "gearshape.fill", title: "Settings")

            VStack(spacing: screenHeight * 0.012) {
                hapticsRow

                Button {
                    showAbout = true
                } label: {
                    HStack(spacing: screenHeight * 0.014) {
                        Image(systemName: "info.circle")
                            .font(.system(size: screenHeight * 0.022))
                            .foregroundStyle(.white)
                            .frame(width: screenHeight * 0.036)

                        Text("About")
                            .font(.custom("Inter", size: screenHeight * 0.019))
                            .foregroundStyle(.white)

                        Spacer(minLength: 0)
                    }
                    .padding(screenHeight * 0.018)
                    .background(cardBackground)
                }
                .buttonStyle(.plain)

                Button {
                    showClearConfirm = true
                } label: {
                    HStack(spacing: screenHeight * 0.014) {
                        Image(systemName: "trash")
                            .font(.system(size: screenHeight * 0.022))
                            .foregroundStyle(Color(red: 0.95, green: 0.42, blue: 0.45))
                            .frame(width: screenHeight * 0.036)

                        Text("Clear Data")
                            .font(.custom("Inter", size: screenHeight * 0.019))
                            .foregroundStyle(Color(red: 0.95, green: 0.42, blue: 0.45))

                        Spacer(minLength: 0)
                    }
                    .padding(screenHeight * 0.018)
                    .background(cardBackground)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var hapticsRow: some View {
        HStack(spacing: screenHeight * 0.014) {
            Image(systemName: "gearshape")
                .font(.system(size: screenHeight * 0.022))
                .foregroundStyle(.white)
                .frame(width: screenHeight * 0.036)

            Text("Haptics")
                .font(.custom("Inter", size: screenHeight * 0.019))
                .foregroundStyle(.white)

            Spacer(minLength: 0)

            ProfileHapticsToggle(isOn: $breathingHapticsEnabled)
        }
        .padding(screenHeight * 0.018)
        .background(cardBackground)
    }

    private func sectionTitle(icon: String, title: String) -> some View {
        HStack(spacing: screenHeight * 0.01) {
            Image(systemName: icon)
                .font(.system(size: screenHeight * 0.022))
                .foregroundStyle(Color("gradient_1"))

            Text(title)
                .font(.custom("Georgia", size: screenHeight * 0.026))
                .foregroundStyle(.white)
        }
    }

    private var cardBackground: some View {
        RoundedRectangle(cornerRadius: screenHeight * 0.02, style: .continuous)
            .fill(Color.white.opacity(0.055))
            .overlay(
                RoundedRectangle(cornerRadius: screenHeight * 0.02, style: .continuous)
                    .stroke(Color.white.opacity(0.12), lineWidth: 1)
            )
    }
}

/// Жёлтый трек как у системного переключателя; меньший чёрный «ползунок».
private struct ProfileHapticsToggle: View {
    @Binding var isOn: Bool

    private var trackWidth: CGFloat { screenHeight * 0.054 }
    private var trackHeight: CGFloat { screenHeight * 0.029 }
    private var thumbDiameter: CGFloat { screenHeight * 0.019 }

    private var horizontalInset: CGFloat {
        max(3, (trackHeight - thumbDiameter) / 2)
    }

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.22)) {
                isOn.toggle()
            }
        } label: {
            ZStack {
                Capsule()
                    .fill(Color("gradient_1"))
                    .frame(width: trackWidth, height: trackHeight)

                HStack(spacing: 0) {
                    if isOn {
                        Spacer(minLength: 0)
                    }
                    Circle()
                        .fill(Color.black)
                        .frame(width: thumbDiameter, height: thumbDiameter)
                    if !isOn {
                        Spacer(minLength: 0)
                    }
                }
                .padding(.horizontal, horizontalInset)
            }
            .frame(width: trackWidth, height: trackHeight)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Haptics")
        .accessibilityValue(isOn ? "On" : "Off")
    }
}

private struct ProfileAwarenessLevelCard: View {
    let calmPoints: Int

    private var tier: AwarenessTier {
        AwarenessTier.tier(forCalmPoints: calmPoints)
    }

    private var progress: Double {
        AwarenessTier.progressToNextTier(calPoints: calmPoints)
    }

    private var percentToNext: Int {
        Int(round(progress * 100))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.016) {
            HStack(alignment: .top, spacing: screenHeight * 0.016) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color("gradient_1"), Color("gradient_2")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: screenHeight * 0.076, height: screenHeight * 0.076)

                    Text("👑")
                        .font(.system(size: screenHeight * 0.036))
                }

                VStack(alignment: .leading, spacing: screenHeight * 0.006) {
                    Text(tier.title)
                        .font(.custom("Georgia", size: screenHeight * 0.028))
                        .foregroundStyle(.white)

                    Text("Level \(tier.displayLevel) of 4")
                        .font(.custom("Inter", size: screenHeight * 0.016))
                        .foregroundStyle(Color.white.opacity(0.52))
                }

                Spacer(minLength: 0)
            }

            awarenessProgressBar(fraction: progress)

            HStack {
                Spacer(minLength: 0)
                if let next = AwarenessTier.nextTierTitle(calPoints: calmPoints) {
                    Text("\(percentToNext)% to \(next)")
                        .font(.custom("Inter", size: screenHeight * 0.015))
                        .foregroundStyle(Color.white.opacity(0.48))
                } else {
                    Text("You have reached Silent Master")
                        .font(.custom("Inter", size: screenHeight * 0.015))
                        .foregroundStyle(Color.white.opacity(0.48))
                }
            }

            ProfileMilestoneTrack(calmPoints: calmPoints)
                .padding(.top, screenHeight * 0.006)
        }
        .padding(screenHeight * 0.02)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: screenHeight * 0.024, style: .continuous)
                .fill(Color.white.opacity(0.055))
        )
        .overlay(
            RoundedRectangle(cornerRadius: screenHeight * 0.024, style: .continuous)
                .stroke(Color.white.opacity(0.14), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.42), radius: screenHeight * 0.026, x: 0, y: screenHeight * 0.014)
        .shadow(color: Color("gradient_1").opacity(0.18), radius: screenHeight * 0.034, x: 0, y: 0)
    }

    private func awarenessProgressBar(fraction: Double) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.12))
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color("gradient_1"), Color("gradient_2")],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(geo.size.width * fraction, fraction > 0 ? 6 : 0))
            }
        }
        .frame(height: max(screenHeight * 0.009, 8))
    }
}

private struct ProfileMilestoneTrack: View {
    let calmPoints: Int

    var body: some View {
        VStack(spacing: screenHeight * 0.01) {
            HStack(spacing: 0) {
                ForEach(0 ..< 4, id: \.self) { idx in
                    Circle()
                        .fill(
                            AwarenessTier.isMilestoneReached(calPoints: calmPoints, index: idx)
                                ? Color("gradient_1")
                                : Color.white.opacity(0.22)
                        )
                        .frame(width: screenHeight * 0.016, height: screenHeight * 0.016)

                    if idx < 3 {
                        Rectangle()
                            .fill(Color.white.opacity(0.15))
                            .frame(height: 2)
                            .frame(maxWidth: .infinity)
                    }
                }
            }

            HStack {
                ForEach(0 ..< 4, id: \.self) { idx in
                    Text(AwarenessTier(rawValue: idx)?.milestoneLabel ?? "")
                        .font(.custom("Inter", size: screenHeight * 0.011))
                        .foregroundStyle(Color.white.opacity(0.42))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
}

private struct ProfileJournalEntryRow: View {
    let entry: JournalCalendarEntry

    private var titleText: String {
        let raw = entry.whatHappened.trimmingCharacters(in: .whitespacesAndNewlines)
        if !raw.isEmpty { return raw }
        switch entry.kind {
        case .rush: return "Rush moment"
        case .pause: return "Pause"
        case .calm: return "Calm moment"
        }
    }

    private var triggerHighlight: String {
        InsightsAnalytics.triggerDisplayLabel(entry.trigger.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    private var dateLine: String {
        let f = DateFormatter()
        f.locale = Locale.autoupdatingCurrent
        f.setLocalizedDateFormatFromTemplate("MMM d")
        return f.string(from: entry.dayStart)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: screenHeight * 0.008) {
            Text(titleText)
                .font(.custom("Georgia", size: screenHeight * 0.021))
                .foregroundStyle(.white)

            journalSubtitle
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(screenHeight * 0.018)
        .background(
            RoundedRectangle(cornerRadius: screenHeight * 0.02, style: .continuous)
                .fill(Color.white.opacity(0.055))
        )
        .overlay(
            RoundedRectangle(cornerRadius: screenHeight * 0.02, style: .continuous)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }

    private var journalSubtitle: some View {
        HStack(spacing: 0) {
            Text(dateLine)
                .font(.custom("Inter", size: screenHeight * 0.015))
                .foregroundStyle(Color.white.opacity(0.48))

            if !triggerHighlight.isEmpty {
                Text(" • ")
                    .font(.custom("Inter", size: screenHeight * 0.015))
                    .foregroundStyle(Color.white.opacity(0.48))

                Text(triggerHighlight)
                    .font(.custom("Inter", size: screenHeight * 0.015))
                    .foregroundStyle(Color("gradient_1"))
            }
        }
    }
}

#Preview {
    ZStack {
        Image("appBG")
            .resizable()
            .scaledToFit()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()

        ProfileTabView()
            .environmentObject(JournalEntriesStore(usePersistentStorage: false))
    }
}
