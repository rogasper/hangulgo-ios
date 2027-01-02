import SwiftUI

struct ProgresView: View {
    let tts: KoreanTTSService
    let profile: UserProfileEntity?
    let cards: [VocabCardEntity]
    let metrics: [MasteryMetricEntity]
    let averageMasteryPct: Int
    let masteredWritingCount: Int
    let onUpdateDisplayName: (String) -> Void
    let onSetReminder: (Bool, Int?, Int?) -> Void
    let onSendTestNotification: () -> Void
    let onResetAllProgress: () -> Void

    @State private var showEditNameAlert = false
    @State private var draftName = ""
    @State private var showResetAlert = false
    @State private var permissionDeniedNote = false

    private let reminderTimePresets: [(hour: Int, minute: Int)] = [
        (8, 0),
        (12, 30),
        (19, 0),
        (21, 0)
    ]

    private var roadmapPhases: [(phase: String, label: String, pct: String, active: Bool)] {
        let writingPct = min(100, max(0, (masteredWritingCount * 100) / 40))
        let phase1Pct = min(100, max(0, (averageMasteryPct + writingPct) / 2))
        let reviewedCount = cards.filter { $0.reps > 0 }.count
        let phase2Pct = cards.isEmpty ? 0 : min(100, max(0, (reviewedCount * 100) / cards.count))
        let stableCount = cards.filter { $0.stateRaw == "REVIEW" && $0.stability >= 7.0 }.count
        let phase3Pct = cards.isEmpty ? 0 : min(100, max(0, (stableCount * 100) / cards.count))

        return [
            ("Minggu 1–4", "Hangul, Batchim & HVPT Intensif", "\(phase1Pct)%", phase1Pct < 80),
            ("Bulan 2–3", "Blocked Domain Decks & Spec Fading", "\(phase2Pct)%", phase1Pct >= 80 && phase2Pct < 80),
            ("Bulan 4–6", "Raw Spec 98% Coverage & Meeting", "\(phase3Pct)%", phase1Pct >= 80 && phase2Pct >= 80)
        ]
    }

    private var displayName: String {
        let name = profile?.displayName.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return name.isEmpty ? "Learner" : name
    }

    private var totalXP: Int {
        profile?.xp ?? 0
    }

    private var streakDays: Int {
        profile?.streakDays ?? 0
    }

    private var reminderEnabled: Bool {
        profile?.reminderEnabled ?? false
    }

    private var reminderHour: Int {
        profile?.reminderHour ?? 19
    }

    private var reminderMinute: Int {
        profile?.reminderMinute ?? 0
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                headerSection
                profileAndSettingsCard
                statsCard
                heatmapCard
                roadmapCard
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 108)
        }
        .background(HangulGOColor.paper100)
        .alert("Edit Nama Profil", isPresented: $showEditNameAlert) {
            TextField("Nama kamu", text: $draftName)
            Button("Batal", role: .cancel) {}
            Button("Simpan") {
                onUpdateDisplayName(draftName)
            }
        } message: {
            Text("Nama ditampilkan di profil progres belajarmu.")
        }
        .alert("Reset Semua Progres?", isPresented: $showResetAlert) {
            Button("Batal", role: .cancel) {}
            Button("Reset Sekarang", role: .destructive) {
                onResetAllProgress()
            }
        } message: {
            Text("Semua XP, streak, jadwal ulasan FSRS-6, dan progres latihan menulis (0/3) akan kembali ke awal. Nama profil dan pengaturan pengingat tetap tersimpan.")
        }
    }

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Progres & Profil")
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .tracking(-0.4)
                Text("Target kompetensi < 6 bulan")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(HangulGOColor.slate500)
            }
            Spacer()
            MascotSpecChipView(size: 44)
        }
    }

    private var profileAndSettingsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            // Profile Row
            HStack(spacing: 12) {
                Text(String(displayName.prefix(1)).uppercased())
                    .font(.system(size: 18, weight: .black))
                    .foregroundStyle(HangulGOColor.volt500)
                    .frame(width: 44, height: 44)
                    .background(HangulGOColor.onyx800)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(displayName)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(HangulGOColor.onyx800)
                    Text("\(totalXP) XP · \(masteredWritingCount) huruf hafal tulis")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(HangulGOColor.slate500)
                }

                Spacer()

                Button {
                    draftName = displayName
                    showEditNameAlert = true
                } label: {
                    Text("Edit")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(HangulGOColor.paper100)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(HangulGOColor.slate200, lineWidth: 1))
                }
                .buttonStyle(NeoPressButtonStyle())
            }

            Divider().overlay(HangulGOColor.paper200)

            // FSRS-6 Daily Reminder
            VStack(alignment: .leading, spacing: 10) {
                Toggle(
                    isOn: Binding(
                        get: { reminderEnabled },
                        set: { wantEnabled in
                            if wantEnabled {
                                Task { @MainActor in
                                    let granted = await FSRSReminderScheduler.requestAuthorization()
                                    if granted {
                                        permissionDeniedNote = false
                                        onSetReminder(true, nil, nil)
                                    } else {
                                        permissionDeniedNote = true
                                        onSetReminder(false, nil, nil)
                                    }
                                }
                            } else {
                                permissionDeniedNote = false
                                onSetReminder(false, nil, nil)
                            }
                        }
                    )
                ) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Pengingat Ulasan FSRS-6")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(HangulGOColor.onyx800)
                        Text(
                            reminderEnabled
                                ? String(format: "Aktif setiap hari pukul %02d:%02d", reminderHour, reminderMinute)
                                : "Ingatkan saat ada kartu jatuh tempo"
                        )
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(HangulGOColor.slate500)
                    }
                }
                .tint(HangulGOColor.onyx800)

                if permissionDeniedNote {
                    Text("Izin notifikasi ditolak. Aktifkan di Pengaturan > Notifikasi > 한글GO!.")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(HangulGOColor.popCoral)
                }

                if reminderEnabled {
                    HStack(spacing: 6) {
                        ForEach(reminderTimePresets, id: \.hour) { preset in
                            let selected = preset.hour == reminderHour && preset.minute == reminderMinute
                            Button {
                                onSetReminder(true, preset.hour, preset.minute)
                            } label: {
                                Text(String(format: "%02d:%02d", preset.hour, preset.minute))
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundStyle(selected ? HangulGOColor.paper50 : HangulGOColor.onyx800)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(selected ? HangulGOColor.onyx800 : HangulGOColor.paper100)
                                    .clipShape(Capsule())
                                    .overlay(
                                        Capsule().stroke(
                                            selected ? HangulGOColor.onyx800 : HangulGOColor.slate200,
                                            lineWidth: 1
                                        )
                                    )
                            }
                            .buttonStyle(NeoPressButtonStyle())
                        }
                    }

                    Button {
                        onSendTestNotification()
                    } label: {
                        Text("Kirim notifikasi tes")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(HangulGOColor.onyx800)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(HangulGOColor.paper100)
                            .clipShape(Capsule())
                            .overlay(Capsule().stroke(HangulGOColor.slate200, lineWidth: 1))
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
            }

            Divider().overlay(HangulGOColor.paper200)

            // Reset Progress Row
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Reset Progres Belajar")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(HangulGOColor.onyx800)
                    Text("Mulai ulang XP, streak, FSRS-6 & hafal tulis dari 0")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(HangulGOColor.slate500)
                }

                Spacer()

                Button {
                    showResetAlert = true
                } label: {
                    Text("Reset")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(HangulGOColor.popCoral)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(HangulGOColor.popCoral.opacity(0.1))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(HangulGOColor.popCoral.opacity(0.35), lineWidth: 1))
                }
                .buttonStyle(NeoPressButtonStyle())
            }
        }
        .padding(16)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 20, shadow: .small)
    }

    private var statsCard: some View {
        HStack(spacing: 0) {
            statCol(value: "\(averageMasteryPct)%", label: "Mastery")
            statCol(value: "\(totalXP)", label: "Total XP")
            statCol(value: "\(streakDays) Hari", label: "Streak")
        }
        .padding(.vertical, 16)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 20, shadow: .small)
    }

    private func statCol(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(HangulGOColor.onyx800)
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(HangulGOColor.slate500)
        }
        .frame(maxWidth: .infinity)
    }

    private var heatmapCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mastery Heatmap")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(HangulGOColor.onyx800)
                    Text("Ketuk huruf untuk mendengar pelafalan")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(HangulGOColor.slate500)
                }
                Spacer()
                Text("Avg \(averageMasteryPct)%")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(HangulGOColor.paper100)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(HangulGOColor.slate200, lineWidth: 1))
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                ForEach(metrics, id: \.glyph) { metric in
                    Button {
                        tts.speak(metric.glyph, rate: 0.95, pitch: 1.0)
                    } label: {
                        VStack(spacing: 2) {
                            Text(metric.glyph)
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(HangulGOColor.onyx800)
                            Text("\(metric.accuracyPct)%")
                                .font(.system(size: 9, weight: .medium, design: .monospaced))
                                .foregroundStyle(HangulGOColor.slate500)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(tileColor(for: metric.accuracyPct, attempts: metric.attempts))
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(HangulGOColor.slate200, lineWidth: 1)
                        )
                    }
                    .buttonStyle(NeoPressButtonStyle())
                }
            }
        }
        .padding(16)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 20, shadow: .small)
    }

    private func tileColor(for pct: Int, attempts: Int) -> Color {
        if attempts == 0 {
            return HangulGOColor.paper100
        }
        if pct >= 85 {
            return HangulGOColor.volt500.opacity(0.32)
        } else if pct >= 75 {
            return HangulGOColor.paper100
        } else {
            return HangulGOColor.popCoral.opacity(0.14)
        }
    }

    private var roadmapCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Peta Target < 6 Bulan")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(HangulGOColor.onyx800)
                .padding(.bottom, 8)

            ForEach(Array(roadmapPhases.enumerated()), id: \.element.phase) { idx, item in
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.phase)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(item.active ? HangulGOColor.onyx800 : HangulGOColor.slate500)
                        Text(item.label)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(HangulGOColor.onyx800)
                    }
                    Spacer()
                    Text(item.pct)
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(item.active ? HangulGOColor.volt500.opacity(0.45) : HangulGOColor.paper100)
                        .clipShape(Capsule())
                }
                .padding(.vertical, 10)

                if idx < roadmapPhases.count - 1 {
                    Divider().overlay(HangulGOColor.paper200)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 20, shadow: .small)
    }
}
