import SwiftData
import SwiftUI

struct MainTabShellView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(sort: \VocabCardEntity.sortOrder) private var cards: [VocabCardEntity]
    @Query(sort: \MasteryMetricEntity.sortOrder) private var metrics: [MasteryMetricEntity]
    @Query(sort: \DailyTaskEntity.sortOrder) private var tasks: [DailyTaskEntity]
    @Query private var writingProgressItems: [WritingProgressEntity]
    @Query private var profiles: [UserProfileEntity]

    @State private var session = AppSessionState()
    @State private var tts = KoreanTTSService()
    @State private var seedErrorMessage: String? = nil

    private let scheduler = FSRS6Scheduler()

    private var profile: UserProfileEntity? {
        profiles.first
    }

    private var writingProgressMap: [String: WritingProgressEntity] {
        Dictionary(uniqueKeysWithValues: writingProgressItems.map { ($0.glyph, $0) })
    }

    private var masteredWritingCount: Int {
        writingProgressItems.filter { $0.repCount >= 3 }.count
    }

    private var averageMasteryPct: Int {
        guard !metrics.isEmpty else { return 0 }
        let total = metrics.reduce(0) { $0 + $1.accuracyPct }
        return Int((Double(total) / Double(metrics.count)).rounded())
    }

    private var noRomanizationActive: Bool {
        profile?.isNoRomanizationActive(averageMasteryPct: averageMasteryPct) ?? (averageMasteryPct >= 85)
    }
    
    private var dueCards: [VocabCardEntity] {
        let queueItems = cards.map { FSRSQueueItem(id: $0.cardId, snapshot: $0.fsrsSnapshot) }
        let orderedIds = scheduler.buildDueQueue(items: queueItems, freezeNewCards: profile?.freezeNewCards ?? false).map(\.id)
        let cardsById = Dictionary(uniqueKeysWithValues: cards.map { ($0.cardId, $0)})
        
        return orderedIds.compactMap { cardsById[$0] }
    }

    private var dueCount: Int {
        dueCards.count
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            HangulGOColor.paper100.ignoresSafeArea()

            VStack(spacing: 0) {
                if let banner = tts.lastBannerText {
                    audioToastBanner(banner)
                }

                if let seedErrorMessage {
                    Text(seedErrorMessage)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(HangulGOColor.paper50)
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(HangulGOColor.popCoral)
                }

                Group {
                    switch session.activeTab {
                    case .beranda:
                        BerandaView(
                            session: session,
                            tts: tts,
                            cards: cards,
                            tasks: tasks,
                            profile: profile,
                            averageMasteryPct: averageMasteryPct,
                            noRomanizationActive: noRomanizationActive,
                            dueCount: dueCount,
                            onToggleNoRomanization: toggleNoRomanization,
                            onToggleFreezeNewCards: toggleFreezeNewCards,
                            onClaimTask: claimTask,
                            onStartTask: startTask
                        )
                    case .modul:
                        ModulView(session: session)
                    case .glossary:
                        GlossaryView(
                            session: session,
                            tts: tts,
                            cards: cards,
                            noRomanizationActive: noRomanizationActive,
                            onToggleSRSDeck: toggleSRSDeck,
                            onAddCustomTerm: addCustomTerm
                        )
                    case .progres:
                        ProgresView(
                            tts: tts,
                            profile: profile,
                            cards: cards,
                            metrics: metrics,
                            averageMasteryPct: averageMasteryPct,
                            masteredWritingCount: masteredWritingCount,
                            onUpdateDisplayName: updateDisplayName,
                            onSetReminder: setReminder,
                            onSendTestNotification: sendTestReminderNotification,
                            onResetAllProgress: resetAllProgress
                        )
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }

            if !session.studyModeOpen && !session.fsrsReviewOpen {
                floatingPillDock
                    .padding(.horizontal, 14)
                    .padding(.bottom, 10)
            }

            if session.studyModeOpen {
                StudySessionView(
                    session: session,
                    tts: tts,
                    payload: session.seedPayload,
                    writingProgress: writingProgressMap,
                    xp: profile?.xp ?? 0,
                    noRomanizationActive: noRomanizationActive,
                    onToggleNoRomanization: toggleNoRomanization,
                    onEarnXP: earnXP,
                    onRecordMastery: recordMastery,
                    onRecordWritingStep: recordWritingStep,
                    onResetWritingGlyph: resetWritingGlyph,
                    onReviewWordWithFSRS: reviewWordWithFSRS
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(20)
            }
            
            if session.fsrsReviewOpen {
                FSRSReviewSessionView(
                    session: session,
                    tts: tts,
                    dueCards: dueCards,
                    allCards: cards,
                    scheduler: scheduler,
                    freezeNewCards: profile?.freezeNewCards ?? false,
                    xp: profile?.xp ?? 0,
                    noRomanizationActive: noRomanizationActive,
                    onToggleNoRomanization: toggleNoRomanization,
                    onRateCard: rateCardWithFSRS
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(25)
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.88), value: session.studyModeOpen)
        .animation(.spring(response: 0.3, dampingFraction: 0.88), value: session.fsrsReviewOpen)
        .task {
            do {
                let payload = try SeedRepository.seedIfNeeded(into: modelContext)
                session.seedPayload = payload
                syncWidgetSnapshot()
            } catch {
                seedErrorMessage = error.localizedDescription
            }
        }
        .onOpenURL { url in
            guard let link = WidgetDeepLink.parse(url) else { return }
            switch link {
            case .fsrsReview:
                session.openFSRSReview()
            case .study(let mode):
                session.openStudy(mode: mode)
            }
        }
    }

    // MARK: - Audio Toast Banner

    private func audioToastBanner(_ text: String) -> some View {
        HStack(spacing: 8) {
            HangulGOIcon(kind: .speaker, size: 14, color: HangulGOColor.volt400)
            Text(text)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(HangulGOColor.paper50)
                .lineLimit(1)
            Spacer()
            Button {
                tts.dismissBanner()
            } label: {
                HangulGOIcon(kind: .close, size: 13, color: HangulGOColor.slate400)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 9)
        .background(HangulGOColor.onyx800)
    }

    // MARK: - Floating Dark Pill Dock

    private var floatingPillDock: some View {
        ZStack(alignment: .bottom) {
            HStack(spacing: 0) {
                dockTabButton(tab: .beranda, icon: .home, label: "Beranda")
                dockTabButton(tab: .modul, icon: .blocks, label: "Modul")

                Color.clear
                    .frame(height: 40)
                    .frame(maxWidth: .infinity)

                dockTabButton(tab: .glossary, icon: .bookCode, label: "Glossary")
                dockTabButton(tab: .progres, icon: .userChart, label: "Progres")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(HangulGOColor.onyx800)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(HangulGOColor.onyx700, lineWidth: 1)
            )
            .shadow(color: HangulGOColor.onyx800.opacity(0.18), radius: 12, x: 0, y: 6)

            Button {
                session.openStudy(mode: 1)
            } label: {
                VStack(spacing: 2) {
                    HangulGOIcon(kind: .bolt, size: 16, color: HangulGOColor.onyx800)

                    Text("MULAI")
                        .font(.system(size: 8, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                }
                .frame(width: 56, height: 56)
                .background(HangulGOColor.volt500)
                .clipShape(Circle())
                .overlay(Circle().stroke(HangulGOColor.paper100, lineWidth: 3))
                .shadow(color: HangulGOColor.onyx800.opacity(0.2), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(NeoPressButtonStyle(scale: 0.94))
            .padding(.bottom, 14)
        }
    }

    private func dockTabButton(tab: AppTab, icon: HangulGOIconKind, label: String) -> some View {
        let selected = session.activeTab == tab
        let tint = selected ? HangulGOColor.volt400 : HangulGOColor.slate400
        return Button {
            session.activeTab = tab
        } label: {
            VStack(spacing: 4) {
                HangulGOIcon(kind: icon, size: 17, color: tint)
                Text(label)
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(tint)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
        }
        .buttonStyle(NeoPressButtonStyle())
    }

    // MARK: - SwiftData Actions

    private func ensureProfile() -> UserProfileEntity {
        if let existing = profiles.first {
            return existing
        }
        let created = UserProfileEntity()
        modelContext.insert(created)
        return created
    }

    private func toggleNoRomanization() {
        let user = ensureProfile()
        let nextValue = !noRomanizationActive
        user.manualNoRomanizationOverride = nextValue
        try? modelContext.save()
        syncWidgetSnapshot()
    }

    private func toggleFreezeNewCards() {
        let user = ensureProfile()
        user.freezeNewCards.toggle()
        try? modelContext.save()
        syncWidgetSnapshot()
    }

    private func claimTask(_ task: DailyTaskEntity) {
        guard task.statusRaw == "claimable" else { return }
        let user = ensureProfile()
        user.xp += task.rewardXP
        task.statusRaw = "done"
        try? modelContext.save()
        syncWidgetSnapshot()
    }

    private func startTask(_ task: DailyTaskEntity) {
        if task.statusRaw == "todo" {
            task.statusRaw = "claimable"
            try? modelContext.save()
        }
        session.openStudy(mode: task.targetMode)
    }
    
    private func earnXP(_ amount: Int) {
        guard amount > 0 else { return }
        let user = ensureProfile()
        user.xp += amount
        user.lastStudyTimestamp = Int64(Date().timeIntervalSince1970)
        try? modelContext.save()
    }
    
    private func rateCardWithFSRS(_ card: VocabCardEntity, rating: ReviewRating) {
        let now = Date()
        let updated = scheduler.review(snapshot: card.fsrsSnapshot, rating: rating, now: now)
        card.apply(snapshot: updated)
        card.inSRSDeck = true
        
        let user = ensureProfile()
        user.xp += 15
        if user.lastStudyTimestamp > 0 {
            let lastDate = Date(timeIntervalSince1970: TimeInterval(user.lastStudyTimestamp))
            if !Calendar.current.isDateInToday(lastDate) {
                user.streakDays += 1
            }
        } else {
            user.streakDays = max(1, user.streakDays)
        }
        user.lastStudyTimestamp = Int64(now.timeIntervalSince1970)
        try? modelContext.save()
        syncWidgetSnapshot()
    }

    private func recordWritingStep(_ glyph: String) {
        let existing = writingProgressItems.first(where: { $0.glyph == glyph })
        let entity: WritingProgressEntity
        if let existing {
            entity = existing
        } else {
            entity = WritingProgressEntity(glyph: glyph)
            modelContext.insert(entity)
        }
        let nextReps = min(3, entity.repCount + 1)
        let shouldAwardXP = nextReps >= 3 && !entity.rewarded
        entity.repCount = nextReps
        if shouldAwardXP {
            entity.rewarded = true
            earnXP(15)
        }
        try? modelContext.save()
    }

    private func resetWritingGlyph(_ glyph: String) {
        guard let existing = writingProgressItems.first(where: { $0.glyph == glyph }) else { return }
        existing.repCount = 0
        try? modelContext.save()
    }

    private func updateDisplayName(_ rawName: String) {
        let trimmed = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        let user = ensureProfile()
        user.displayName = trimmed.isEmpty ? "Learner" : String(trimmed.prefix(32))
        try? modelContext.save()
    }

    private func setReminder(enabled: Bool, hour: Int?, minute: Int?) {
        let user = ensureProfile()
        let nextHour = hour ?? user.reminderHour
        let nextMinute = minute ?? user.reminderMinute
        user.reminderEnabled = enabled
        user.reminderHour = nextHour
        user.reminderMinute = nextMinute
        try? modelContext.save()

        if enabled {
            FSRSReminderScheduler.scheduleDaily(
                hour: nextHour,
                minute: nextMinute,
                dueCount: dueCount,
                topWord: dueCards.first?.hangul ?? cards.first?.hangul
            )
        } else {
            FSRSReminderScheduler.cancel()
        }
    }

    private func sendTestReminderNotification() {
        FSRSReminderScheduler.sendTestNotification(
            dueCount: dueCount,
            topWord: dueCards.first?.hangul ?? cards.first?.hangul
        )
    }

    private func resetAllProgress() {
        for card in cards { modelContext.delete(card) }
        for metric in metrics { modelContext.delete(metric) }
        for task in tasks { modelContext.delete(task) }
        for wp in writingProgressItems { modelContext.delete(wp) }

        let user = ensureProfile()
        user.xp = 0
        user.streakDays = 0
        user.lastStudyTimestamp = 0
        user.freezeNewCards = false
        user.manualNoRomanizationOverride = nil
        try? modelContext.save()

        if let payload = try? SeedRepository.seedIfNeeded(into: modelContext) {
            session.seedPayload = payload
        }
        session.activeDomainTag = "ALL"
        session.searchQuery = ""
        syncWidgetSnapshot()
    }
    
    private func recordMastery(glyph: String, isCorrect: Bool) {
        guard let metric = metrics.first(where: { $0.glyph == glyph }) else { return }
        metric.attempts += 1
        if isCorrect{
            metric.correctCount += 1
        }
        metric.accuracyPct = min(100, max(0, Int((Double(metric.correctCount) / Double(metric.attempts) * 100.0).rounded())))
        try? modelContext.save()
        syncWidgetSnapshot()
    }
    
    private func reviewWordWithFSRS(_ hangul: String) {
        guard let card = cards.first(where: { $0.hangul == hangul }) else { return }
        let updated = scheduler.review(snapshot: card.fsrsSnapshot, rating: .good)
        card.apply(snapshot: updated)
        card.inSRSDeck = true
        try? modelContext.save()
        syncWidgetSnapshot()
    }

    private func toggleSRSDeck(_ card: VocabCardEntity) {
        card.inSRSDeck.toggle()
        try? modelContext.save()
        syncWidgetSnapshot()
    }

    private func addCustomTerm(_ draft: CustomTermDraft) {
        let entity = VocabCardEntity(
            cardId: "custom_\(UUID().uuidString.prefix(8))",
            domain: draft.domain,
            tagKey: draft.tagKey,
            hangul: draft.hangul,
            spokenHangul: draft.spokenHangul,
            romanization: draft.romanization,
            meaningId: draft.meaningId,
            batchimRule: "custom",
            batchimBreakdown: draft.batchimBreakdown,
            inSRSDeck: draft.addToSRSDeck,
            sortOrder: cards.count
        )
        modelContext.insert(entity)
        try? modelContext.save()
        syncWidgetSnapshot()
    }
    
    private func syncWidgetSnapshot() {
        let featured = dueCards.first ?? cards.first
        let fallback = WidgetSnapshotStore.fallbackSnapshot()
        let snapshot = HangulGOWidgetSnapshot(
            hangul: featured?.hangul ?? fallback.hangul,
            spokenHangul: featured?.spokenHangul ?? fallback.spokenHangul,
            romanization: featured?.romanization ?? fallback.romanization,
            meaningId: featured?.meaningId ?? fallback.meaningId,
            batchimBreakdown: featured?.batchimBreakdown ?? fallback.batchimBreakdown,
            tagKey: featured?.tagKey ?? fallback.tagKey,
            dueCount: dueCount,
            streakDays: profile?.streakDays ?? fallback.streakDays,
            averageMasteryPct: averageMasteryPct,
            noRomanizationActive: noRomanizationActive,
            freezeNewCards: profile?.freezeNewCards ?? false,
            updatedAt: Date()
        )
        WidgetSnapshotStore.save(snapshot)
    }
}

#Preview {
    MainTabShellView()
        .modelContainer(for: HangulGOSchema.models, inMemory: true)
}
