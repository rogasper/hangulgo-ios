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
        let query = session.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let filtered = cards.filter { card in
            let matchDomain = session.activeDomainTag == "ALL" || card.tagKey == session.activeDomainTag
            let matchQuery = query.isEmpty
                || card.hangul.lowercased().contains(query)
                || card.romanization.lowercased().contains(query)
                || card.meaningId.lowercased().contains(query)
            return matchDomain && matchQuery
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
            VStack(spacing: 16) {
                headerSection

                VStack(spacing: 16) {
                    fsrsMissionCard
                    blockedDomainPreviewSection
                    microTasksCard
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 108)
        }
        .background(HangulGOColor.paper100)
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Text("한글GO! FSRS-6")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(HangulGOColor.volt400)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .neoStickerPill(fill: HangulGOColor.onyx800, borderColor: HangulGOColor.onyx800, borderWidth: 1, shadow: .small)

                HStack(spacing: 4) {
                    HangulGOIcon(kind: .flame, size: 12, color: HangulGOColor.popCoral)
                    Text("\(streakDays) Hari · Mastery \(averageMasteryPct)%")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(HangulGOColor.onyx800)
                }
                .padding(.horizontal, 9)
                .padding(.vertical, 5)
                .background(HangulGOColor.paper50.opacity(0.92))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1.5))

                Spacer(minLength: 4)

                Button(action: onToggleNoRomanization) {
                    HStack(spacing: 4) {
                        HangulGOIcon(
                            kind: noRomanizationActive ? .eyeOff : .eye,
                            size: 12,
                            color: noRomanizationActive ? HangulGOColor.paper50 : HangulGOColor.onyx800
                        )
                        Text(noRomanizationActive ? "Buta Latin" : "Latin ON")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(noRomanizationActive ? HangulGOColor.paper50 : HangulGOColor.onyx800)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .neoStickerPill(
                        fill: noRomanizationActive ? HangulGOColor.popCoral : HangulGOColor.paper50,
                        borderColor: HangulGOColor.onyx800,
                        borderWidth: 1.5,
                        shadow: noRomanizationActive ? .small : nil
                    )
                }
                .buttonStyle(NeoPressButtonStyle())
            }

            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Siap Baca Spec Korea!")
                        .font(.system(size: 21, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .tracking(-0.3)

                    HStack(spacing: 4) {
                        Text("Lexical Coverage Spec:")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(HangulGOColor.onyx800.opacity(0.75))
                        Text("95.4%")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(HangulGOColor.onyx800)
                        Text("(Target 95%–98%)")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(HangulGOColor.onyx800.opacity(0.7))
                    }
                }

                Spacer()

                MascotSyllableBotView(size: 62)
            }

            HStack(spacing: 8) {
                HangulGOIcon(kind: .search, size: 15, color: HangulGOColor.onyx800)
                TextField("Cari istilah: 송금, 잔액, 연동, batchim...", text: $session.searchQuery)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                if !session.searchQuery.isEmpty {
                    Button {
                        session.searchQuery = ""
                    } label: {
                        HangulGOIcon(kind: .close, size: 13, color: HangulGOColor.slate500)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .neoStickerPill(fill: HangulGOColor.paper50, borderColor: HangulGOColor.onyx800, borderWidth: 2, shadow: .small)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 18)
        .background(
            LinearGradient(
                colors: [HangulGOColor.volt500, HangulGOColor.volt400, HangulGOColor.paper100],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: 28,
                bottomTrailingRadius: 28,
                topTrailingRadius: 0
            )
        )
    }

    // MARK: - FSRS-6 Mission Card

    private var fsrsMissionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 5) {
                        HangulGOIcon(kind: .bolt, size: 12, color: HangulGOColor.volt400)
                        Text("FSRS-6 · PROTOKOL ANTI-BACKLOG")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(HangulGOColor.volt400)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(HangulGOColor.volt500.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                    Text("Antrian Ulasan: \(dueCount) Kartu")
                        .font(.system(size: 17, weight: .heavy))
                        .foregroundStyle(HangulGOColor.paper50)

                    Text(
                        freezeEnabled
                            ? "Mode Sibuk Aktif: Kartu baru dibekukan, fokus ulasan prioritas."
                            : "Diurutkan berdasar forgetting risk agar beban tetap < 10 menit."
                    )
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(HangulGOColor.slate300)
                    .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 4)

                MascotBatchimStackView(size: 56)
            }

            HStack(spacing: 8) {
                Button {
                    session.openFSRSReview()
                } label: {
                    HStack(spacing: 6) {
                        Text(dueCount > 0 ? "Ulas FSRS-6 (\(dueCount))" : "Ulas FSRS-6")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(HangulGOColor.onyx800)
                        HangulGOIcon(kind: .arrowRight, size: 13, color: HangulGOColor.onyx800)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(HangulGOColor.volt500)
                    .clipShape(Capsule())
                }
                .buttonStyle(NeoPressButtonStyle())

                Button(action: onToggleFreezeNewCards) {
                    HStack(spacing: 5) {
                        HangulGOIcon(
                            kind: .snowflake,
                            size: 13,
                            color: freezeEnabled ? HangulGOColor.onyx800 : HangulGOColor.paper50
                        )
                        Text(freezeEnabled ? "Frozen" : "Freeze Baru")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(freezeEnabled ? HangulGOColor.onyx800 : HangulGOColor.paper50)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(freezeEnabled ? HangulGOColor.popSky : HangulGOColor.onyx700)
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(freezeEnabled ? HangulGOColor.popSky : HangulGOColor.slate500, lineWidth: 1)
                    )
                }
                .buttonStyle(NeoPressButtonStyle())
            }
        }
        .padding(16)
        .neoStickerCard(fill: HangulGOColor.onyx800, borderColor: HangulGOColor.onyx800, cornerRadius: 24)
    }

    // MARK: - Blocked Domain Decks Preview

    private var blockedDomainPreviewSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Blocked Domain Decks (FinTech)")
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundStyle(HangulGOColor.onyx800)
                Spacer()
                Button {
                    session.activeTab = .glossary
                } label: {
                    Text("Semua >")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(HangulGOColor.slate500)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    domainChipButton(tagKey: "ALL", label: "#Semua_Domain")
                    ForEach(session.seedPayload?.domains ?? []) { domain in
                        domainChipButton(tagKey: domain.tagKey, label: domain.chipLabel)
                    }
                }
                .padding(.vertical, 3)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(filteredPreviewCards, id: \.cardId) { card in
                    Button {
                        tts.speak(card.hangul, rate: 0.95, pitch: 1.0)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(card.hangul)
                                    .font(.system(size: 16, weight: .black))
                                    .foregroundStyle(HangulGOColor.onyx800)
                                Spacer()
                                HangulGOIcon(kind: .speaker, size: 13, color: HangulGOColor.onyx800)
                            }

                            PeekableRomanizationText(
                                text: card.romanization,
                                noRomanizationActive: noRomanizationActive,
                                font: .system(size: 10, weight: .bold, design: .monospaced),
                                color: HangulGOColor.popViolet,
                                showUnderlineWhenActive: false
                            )
                            .lineLimit(1)

                            Text(card.meaningId)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(HangulGOColor.slate500)
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 16, shadow: .small)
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
                .font(.system(size: 11, weight: .heavy))
                .foregroundStyle(HangulGOColor.onyx800)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .neoStickerPill(
                    fill: active ? HangulGOColor.volt500 : HangulGOColor.paper50,
                    borderColor: HangulGOColor.onyx800,
                    borderWidth: 2,
                    shadow: active ? .small : nil
                )
        }
        .buttonStyle(NeoPressButtonStyle())
    }

    // MARK: - Micro-Tasks Card

    private var microTasksCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Text("MICRO-SESSIONS")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(HangulGOColor.volt500)
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 1))

                Text("Target Harian (5–10 Menit)")
                    .font(.system(size: 12, weight: .heavy))
                    .foregroundStyle(HangulGOColor.onyx800)

                Spacer()

                Text("\(completedTaskCount)/\(tasks.count)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(HangulGOColor.slate500)
            }

            VStack(spacing: 8) {
                ForEach(tasks, id: \.taskId) { task in
                    HStack(spacing: 8) {
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 6) {
                                Text(task.title)
                                    .font(.system(size: 12, weight: .heavy))
                                    .foregroundStyle(HangulGOColor.onyx800)
                                    .lineLimit(1)

                                Text("+\(task.rewardXP) XP")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(HangulGOColor.popViolet)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(HangulGOColor.popViolet.opacity(0.15))
                                    .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                            }

                            Text(task.subtitle)
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(HangulGOColor.slate500)
                                .lineLimit(1)
                        }

                        Spacer(minLength: 4)

                        taskActionPill(for: task)
                    }
                    .padding(10)
                    .background(HangulGOColor.paper100)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(HangulGOColor.slate200, lineWidth: 1)
                    )
                }
            }
        }
        .padding(14)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
    }

    @ViewBuilder
    private func taskActionPill(for task: DailyTaskEntity) -> some View {
        switch task.statusRaw {
        case "claimable":
            Button {
                onClaimTask(task)
            } label: {
                Text("Klaim XP")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .neoStickerPill(fill: HangulGOColor.volt500)
            }
            .buttonStyle(NeoPressButtonStyle())

        case "done":
            HStack(spacing: 4) {
                Text("Selesai")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(HangulGOColor.slate500)
                HangulGOIcon(kind: .check, size: 11, color: HangulGOColor.slate500)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(HangulGOColor.paper200)
            .clipShape(Capsule())

        default:
            Button {
                onStartTask(task)
            } label: {
                Text("Mulai")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(HangulGOColor.paper50)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(HangulGOColor.onyx800)
                    .clipShape(Capsule())
            }
            .buttonStyle(NeoPressButtonStyle())
        }
    }
}
