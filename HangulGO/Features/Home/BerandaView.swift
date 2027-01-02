import SwiftUI

struct BerandaView: View {
    @Bindable var session: AppSessionState
    let tts: KoreanTTSService
    let cards: [VocabCardEntity]
    let tasks: [DailyTaskEntity]
    let profile: UserProfileEntity?
    let averageMasteryPct: Int
    let noRomanizationActive: Bool
    let dueCount: Int
    let onToggleNoRomanization: () -> Void
    let onToggleFreezeNewCards: () -> Void
    let onClaimTask: (DailyTaskEntity) -> Void
    let onStartTask: (DailyTaskEntity) -> Void

    private var filteredPreviewCards: [VocabCardEntity] {
        let filtered = cards.filter { card in
            session.activeDomainTag == "ALL" || card.tagKey == session.activeDomainTag
        }
        return Array(filtered.prefix(3))
    }

    private var completedTaskCount: Int {
        tasks.filter { $0.statusRaw == "done" }.count
    }

    private var freezeEnabled: Bool {
        profile?.freezeNewCards ?? false
    }

    private var streakDays: Int {
        profile?.streakDays ?? 14
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                headerSection
                fsrsMissionCard
                blockedDomainPreviewSection
                microTasksCard
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 108)
        }
        .background(HangulGOColor.paper100)
    }

    // MARK: - Calm Minimal Header

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("한글GO!")
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .tracking(-0.4)

                HStack(spacing: 5) {
                    HangulGOIcon(kind: .flame, size: 12, color: HangulGOColor.popCoral)
                    Text("\(streakDays) hari · Mastery \(averageMasteryPct)%")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(HangulGOColor.slate500)
                }
            }

            Spacer()

            HStack(spacing: 10) {
                Button(action: onToggleNoRomanization) {
                    HStack(spacing: 5) {
                        HangulGOIcon(
                            kind: noRomanizationActive ? .eyeOff : .eye,
                            size: 13,
                            color: noRomanizationActive ? HangulGOColor.popCoral : HangulGOColor.slate500
                        )
                        Text(noRomanizationActive ? "Buta Latin" : "Latin ON")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(noRomanizationActive ? HangulGOColor.popCoral : HangulGOColor.onyx800)
                    }
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .neoStickerPill(
                        fill: noRomanizationActive ? HangulGOColor.popCoral.opacity(0.12) : HangulGOColor.paper50,
                        borderColor: noRomanizationActive ? HangulGOColor.popCoral.opacity(0.45) : HangulGOColor.slate200
                    )
                }
                .buttonStyle(NeoPressButtonStyle())

                MascotSyllableBotView(size: 42)
            }
        }
    }

    // MARK: - Single Primary Focus Card: FSRS-6

    private var fsrsMissionCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 6) {
                Text("FOKUS HARI INI · FSRS-6")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(HangulGOColor.volt400)
                    .tracking(0.8)

                Text("\(dueCount) Kartu Siap Diulas")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(HangulGOColor.paper50)

                Text(
                    freezeEnabled
                        ? "Mode Sibuk aktif — kartu baru dibekukan sementara."
                        : "Diurutkan berdasarkan risiko lupa agar sesi tetap < 10 menit."
                )
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(HangulGOColor.slate300)
                .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 10) {
                Button {
                    session.openFSRSReview()
                } label: {
                    HStack(spacing: 6) {
                        Text("Mulai Ulasan")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(HangulGOColor.onyx800)
                        HangulGOIcon(kind: .arrowRight, size: 14, color: HangulGOColor.onyx800)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(HangulGOColor.volt500)
                    .clipShape(Capsule())
                }
                .buttonStyle(NeoPressButtonStyle())

                Button(action: onToggleFreezeNewCards) {
                    HStack(spacing: 5) {
                        HangulGOIcon(
                            kind: .snowflake,
                            size: 13,
                            color: freezeEnabled ? HangulGOColor.popSky : HangulGOColor.slate300
                        )
                        Text(freezeEnabled ? "Frozen" : "Freeze")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(freezeEnabled ? HangulGOColor.popSky : HangulGOColor.paper50)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(freezeEnabled ? HangulGOColor.popSky.opacity(0.2) : HangulGOColor.onyx700)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(freezeEnabled ? HangulGOColor.popSky : HangulGOColor.onyx700, lineWidth: 1)
                    )
                }
                .buttonStyle(NeoPressButtonStyle())
            }
        }
        .padding(20)
        .neoStickerCard(fill: HangulGOColor.onyx800, borderColor: HangulGOColor.onyx700, cornerRadius: 24, shadow: .large)
    }

    // MARK: - Blocked Domain Preview

    private var blockedDomainPreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Istilah Pilihan")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(HangulGOColor.onyx800)
                Spacer()
                Button {
                    session.activeTab = .glossary
                } label: {
                    Text("Lihat semua")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(HangulGOColor.slate500)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    domainChipButton(tagKey: "ALL", label: "Semua")
                    ForEach(session.seedPayload?.domains ?? []) { domain in
                        domainChipButton(
                            tagKey: domain.tagKey,
                            label: domain.chipLabel.replacingOccurrences(of: "#", with: "")
                        )
                    }
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                ForEach(filteredPreviewCards, id: \.cardId) { card in
                    Button {
                        tts.speak(card.hangul, rate: 0.95, pitch: 1.0)
                    } label: {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(card.hangul)
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(HangulGOColor.onyx800)
                                    .lineLimit(1)
                                Spacer()
                                HangulGOIcon(kind: .speaker, size: 13, color: HangulGOColor.slate400)
                            }

                            PeekableRomanizationText(
                                text: card.romanization,
                                noRomanizationActive: noRomanizationActive,
                                font: .system(size: 10, weight: .medium, design: .monospaced),
                                color: HangulGOColor.slate500,
                                showUnderlineWhenActive: false
                            )
                            .lineLimit(1)

                            Text(card.meaningId)
                                .font(.system(size: 11, weight: .regular))
                                .foregroundStyle(HangulGOColor.slate500)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 18, shadow: .small)
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
            }
        }
    }

    private func domainChipButton(tagKey: String, label: String) -> some View {
        let active = session.activeDomainTag == tagKey
        return Button {
            session.activeDomainTag = tagKey
        } label: {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(active ? HangulGOColor.paper50 : HangulGOColor.slate500)
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(active ? HangulGOColor.onyx800 : HangulGOColor.paper50)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(active ? HangulGOColor.onyx800 : HangulGOColor.slate200, lineWidth: 1))
        }
        .buttonStyle(NeoPressButtonStyle())
    }

    // MARK: - Daily Micro-Sessions

    private var microTasksCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Target Harian")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(HangulGOColor.onyx800)
                Spacer()
                Text("\(completedTaskCount) dari \(tasks.count) selesai")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(HangulGOColor.slate500)
            }

            VStack(spacing: 0) {
                ForEach(Array(tasks.enumerated()), id: \.element.taskId) { index, task in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(task.title)
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(HangulGOColor.onyx800)
                                .lineLimit(1)

                            Text("\(task.subtitle) · +\(task.rewardXP) XP")
                                .font(.system(size: 11, weight: .regular))
                                .foregroundStyle(HangulGOColor.slate500)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 4)

                        taskActionPill(for: task)
                    }
                    .padding(.vertical, 12)

                    if index < tasks.count - 1 {
                        Divider().overlay(HangulGOColor.paper200)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 20, shadow: .small)
        }
    }

    @ViewBuilder
    private func taskActionPill(for task: DailyTaskEntity) -> some View {
        switch task.statusRaw {
        case "claimable":
            Button {
                onClaimTask(task)
            } label: {
                Text("Klaim")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(HangulGOColor.volt500)
                    .clipShape(Capsule())
            }
            .buttonStyle(NeoPressButtonStyle())

        case "done":
            HStack(spacing: 4) {
                HangulGOIcon(kind: .check, size: 11, color: HangulGOColor.slate400)
                Text("Selesai")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(HangulGOColor.slate400)
            }
            .padding(.horizontal, 11)
            .padding(.vertical, 7)
            .background(HangulGOColor.paper100)
            .clipShape(Capsule())

        default:
            Button {
                onStartTask(task)
            } label: {
                Text("Mulai")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(HangulGOColor.paper100)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(HangulGOColor.slate200, lineWidth: 1))
            }
            .buttonStyle(NeoPressButtonStyle())
        }
    }
}
