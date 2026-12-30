import SwiftUI

struct CustomTermDraft: Sendable {
    let hangul: String
    let spokenHangul: String
    let romanization: String
    let meaningId: String
    let domain: String
    let tagKey: String
    let batchimBreakdown: String
    let addToSRSDeck: Bool
}

struct AddCustomTermSheet: View {
    @Environment(\.dismiss) private var dismiss

    let domains: [DomainSeed]
    let knownHangulWords: Set<String>
    let onSaveTerm: (CustomTermDraft) -> Void

    @State private var selectedTab: Int = 0 // 0: + Istilah Baru, 1: Import Spec
    @State private var hangul: String = ""
    @State private var meaningId: String = ""
    @State private var romanization: String = ""
    @State private var spokenHangul: String = ""
    @State private var selectedDomainTag: String = "송금"
    @State private var addToSRSDeck: Bool = true
    @State private var specInput: String = ""

    private var activeDomain: DomainSeed? {
        domains.first(where: { $0.tagKey == selectedDomainTag }) ?? domains.first
    }

    private var coverageReport: SpecCoverageReport {
        HangulSpecAnalyzer.analyzeCoverage(text: specInput, knownHangulWords: knownHangulWords)
    }

    private var canSave: Bool {
        !hangul.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !meaningId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                headerBar

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 14) {
                        segmentedTabs

                        if selectedTab == 0 {
                            addTermForm
                        } else {
                            importSpecAnalyzer
                        }
                    }
                    .padding(16)
                }
                .background(HangulGOColor.paper100)
            }
            .background(HangulGOColor.paper100.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var headerBar: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("GLOSSARY & SPEC IMPORTER")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(HangulGOColor.onyx800.opacity(0.75))
                Text("Tambah Istilah / Cek Spec")
                    .font(.system(size: 18, weight: .black))
                    .foregroundStyle(HangulGOColor.onyx800)
            }
            Spacer()
            Button {
                dismiss()
            } label: {
                HangulGOIcon(kind: .close, size: 15, color: HangulGOColor.paper50)
                    .frame(width: 34, height: 34)
                    .background(HangulGOColor.onyx800)
                    .clipShape(Circle())
            }
            .buttonStyle(NeoPressButtonStyle())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(HangulGOColor.volt500)
        .overlay(alignment: .bottom) {
            Rectangle().fill(HangulGOColor.onyx800).frame(height: 2)
        }
    }

    private var segmentedTabs: some View {
        HStack(spacing: 4) {
            tabPill(index: 0, title: "+ Istilah Baru")
            tabPill(index: 1, title: "Import Spec")
        }
        .padding(4)
        .background(HangulGOColor.paper200)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1.5))
    }

    private func tabPill(index: Int, title: String) -> some View {
        let active = selectedTab == index
        return Button {
            selectedTab = index
        } label: {
            Text(title)
                .font(.system(size: 12, weight: .heavy))
                .foregroundStyle(active ? HangulGOColor.volt400 : HangulGOColor.onyx800)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(active ? HangulGOColor.onyx800 : Color.clear)
                .clipShape(Capsule())
        }
        .buttonStyle(NeoPressButtonStyle())
    }

    // MARK: - Tab 1: Add Custom Term

    private var addTermForm: some View {
        let trimmedHangul = hangul.trimmingCharacters(in: .whitespacesAndNewlines)
        let breakdown = HangulSpecAnalyzer.autoBatchimBreakdown(for: trimmedHangul)

        return VStack(alignment: .leading, spacing: 12) {
            fieldBox(title: "HANGUL (WAJIB)", placeholder: "Contoh: 환급액", text: $hangul)
            fieldBox(title: "ARTI INDONESIA (WAJIB)", placeholder: "Contoh: Nominal pengembalian dana", text: $meaningId)

            HStack(spacing: 10) {
                fieldBox(title: "ROMANISASI", placeholder: "Opsional", text: $romanization)
                fieldBox(title: "TERUCAP", placeholder: "Default = Hangul", text: $spokenHangul)
            }

            // Domain picker
            VStack(alignment: .leading, spacing: 6) {
                Text("DOMAIN BLOCK")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(HangulGOColor.slate500)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(domains) { domain in
                            let active = selectedDomainTag == domain.tagKey
                            Button {
                                selectedDomainTag = domain.tagKey
                            } label: {
                                Text(domain.chipLabel)
                                    .font(.system(size: 10, weight: .heavy))
                                    .foregroundStyle(HangulGOColor.onyx800)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .neoStickerPill(
                                        fill: active ? HangulGOColor.volt500 : HangulGOColor.paper50,
                                        borderColor: HangulGOColor.onyx800,
                                        borderWidth: 2,
                                        shadow: nil
                                    )
                            }
                            .buttonStyle(NeoPressButtonStyle())
                        }
                    }
                }
            }

            // Auto batchim preview
            VStack(alignment: .leading, spacing: 4) {
                Text("ANALISIS BATCHIM OTOMATIS")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(HangulGOColor.volt400)
                Text(breakdown)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(HangulGOColor.paper50)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(HangulGOColor.onyx800)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            Toggle(isOn: $addToSRSDeck) {
                Text("Masukkan ke antrean FSRS-6")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(HangulGOColor.onyx800)
            }
            .tint(HangulGOColor.onyx800)
            .padding(.horizontal, 4)

            Button {
                let cleanHangul = hangul.trimmingCharacters(in: .whitespacesAndNewlines)
                let cleanMeaning = meaningId.trimmingCharacters(in: .whitespacesAndNewlines)
                let cleanRom = romanization.trimmingCharacters(in: .whitespacesAndNewlines)
                let cleanSpoken = spokenHangul.trimmingCharacters(in: .whitespacesAndNewlines)
                let draft = CustomTermDraft(
                    hangul: cleanHangul,
                    spokenHangul: cleanSpoken.isEmpty ? cleanHangul : cleanSpoken,
                    romanization: cleanRom.isEmpty ? cleanHangul : cleanRom,
                    meaningId: cleanMeaning,
                    domain: activeDomain?.id ?? "remittance_core",
                    tagKey: activeDomain?.tagKey ?? "송금",
                    batchimBreakdown: HangulSpecAnalyzer.autoBatchimBreakdown(for: cleanHangul),
                    addToSRSDeck: addToSRSDeck
                )
                onSaveTerm(draft)
                dismiss()
            } label: {
                Text("Simpan ke Glossary")
                    .font(.system(size: 13, weight: .black))
                    .foregroundStyle(canSave ? HangulGOColor.onyx800 : HangulGOColor.slate400)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .neoStickerPill(
                        fill: canSave ? HangulGOColor.volt500 : HangulGOColor.paper200,
                        borderColor: canSave ? HangulGOColor.onyx800 : HangulGOColor.slate300,
                        borderWidth: 2,
                        shadow: canSave ? .small : nil
                    )
            }
            .disabled(!canSave)
            .buttonStyle(NeoPressButtonStyle())
        }
        .padding(14)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 22)
    }

    private func fieldBox(title: String, placeholder: String, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 9, weight: .heavy))
                .foregroundStyle(HangulGOColor.slate500)
            TextField(placeholder, text: text)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(HangulGOColor.onyx800)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(HangulGOColor.paper100)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 1.5))
        }
    }

    // MARK: - Tab 2: Import Spec & Lexical Coverage Meter

    private var importSpecAnalyzer: some View {
        let report = coverageReport

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("TEMPEL TEKS SPEC KOREA")
                    .font(.system(size: 9, weight: .heavy))
                    .foregroundStyle(HangulGOColor.slate500)
                Spacer()
                Button {
                    specInput = "송금 요청 시 계좌 잔액과 한도를 확인함. 중복 요청은 오류로 반환됨."
                } label: {
                    Text("Contoh Spec")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(HangulGOColor.volt500)
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1))
                }
                .buttonStyle(NeoPressButtonStyle())
            }

            TextEditor(text: $specInput)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(HangulGOColor.onyx800)
                .frame(minHeight: 110)
                .padding(8)
                .scrollContentBackground(.hidden)
                .background(HangulGOColor.paper100)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(HangulGOColor.onyx800, lineWidth: 2))

            // Coverage Meter Card
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("LEXICAL COVERAGE METER")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(HangulGOColor.volt400)
                    Spacer()
                    Text("\(report.coveragePct)% (Target 95%–98%)")
                        .font(.system(size: 10, weight: .heavy, design: .monospaced))
                        .foregroundStyle(HangulGOColor.paper50)
                }

                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(HangulGOColor.paper50.opacity(0.15))
                        Capsule()
                            .fill(report.coveragePct >= 95 ? HangulGOColor.volt500 : HangulGOColor.popCoral)
                            .frame(width: geo.size.width * CGFloat(report.coveragePct) / 100.0)
                    }
                }
                .frame(height: 10)

                Text("\(report.knownTokens.count) dikenal · \(report.unknownTokens.count) belum ada di Glossary")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(HangulGOColor.slate300)
            }
            .padding(12)
            .background(HangulGOColor.onyx800)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            if !report.unknownTokens.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("KATA BELUM DIKENAL (KETUK UNTUK TAMBAH)")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(HangulGOColor.popCoral)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 6)], alignment: .leading, spacing: 6) {
                        ForEach(report.unknownTokens, id: \.self) { token in
                            Button {
                                hangul = HangulSpecAnalyzer.normalizeToken(token)
                                selectedTab = 0
                            } label: {
                                Text("+ \(token)")
                                    .font(.system(size: 11, weight: .heavy))
                                    .foregroundStyle(HangulGOColor.paper50)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(HangulGOColor.popCoral)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1.5))
                            }
                            .buttonStyle(NeoPressButtonStyle())
                        }
                    }
                }
            }

            if !report.knownTokens.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    Text("SUDAH DIKENAL")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(HangulGOColor.slate500)

                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 84), spacing: 6)], alignment: .leading, spacing: 6) {
                        ForEach(report.knownTokens, id: \.self) { token in
                            Text(token)
                                .font(.system(size: 11, weight: .heavy))
                                .foregroundStyle(HangulGOColor.onyx800)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(HangulGOColor.volt400)
                                .clipShape(Capsule())
                                .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1))
                        }
                    }
                }
            }
        }
        .padding(14)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 22)
    }
}
