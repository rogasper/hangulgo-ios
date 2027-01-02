import SwiftUI

struct GlossaryView: View {
    @Bindable var session: AppSessionState
    let tts: KoreanTTSService
    let cards: [VocabCardEntity]
    let noRomanizationActive: Bool
    let onToggleSRSDeck: (VocabCardEntity) -> Void
    let onAddCustomTerm: (CustomTermDraft) -> Void

    @State private var showAddSheet: Bool = false

    private var filteredCards: [VocabCardEntity] {
        let query = session.searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return cards.filter { card in
            let matchDomain = session.activeDomainTag == "ALL" || card.tagKey == session.activeDomainTag
            let matchQuery = query.isEmpty
                || card.hangul.lowercased().contains(query)
                || card.romanization.lowercased().contains(query)
                || card.meaningId.lowercased().contains(query)
            return matchDomain && matchQuery
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                headerSection
                searchBar

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        domainFilterChip(tagKey: "ALL", label: "Semua")
                        ForEach(session.seedPayload?.domains ?? []) { domain in
                            domainFilterChip(
                                tagKey: domain.tagKey,
                                label: domain.chipLabel.replacingOccurrences(of: "#", with: "")
                            )
                        }
                    }
                }

                VStack(spacing: 10) {
                    ForEach(filteredCards, id: \.cardId) { card in
                        glossaryCard(card)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 108)
        }
        .background(HangulGOColor.paper100)
        .sheet(isPresented: $showAddSheet) {
            AddCustomTermSheet(
                domains: session.seedPayload?.domains ?? [],
                knownHangulWords: Set(cards.map(\.hangul)),
                onSaveTerm: onAddCustomTerm
            )
        }
    }

    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Glossary")
                    .font(.system(size: 22, weight: .black))
                    .foregroundStyle(HangulGOColor.onyx800)
                    .tracking(-0.4)
                Text("\(filteredCards.count) istilah FinTech & Umum")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(HangulGOColor.slate500)
            }

            Spacer()

            HStack(spacing: 8) {
                Button {
                    session.openStudy(mode: 3)
                } label: {
                    Text("Spec Fading")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .neoStickerPill(fill: HangulGOColor.paper50, borderColor: HangulGOColor.slate200)
                }
                .buttonStyle(NeoPressButtonStyle())

                Button {
                    showAddSheet = true
                } label: {
                    Text("+ Tambah")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .padding(.horizontal, 13)
                        .padding(.vertical, 8)
                        .background(HangulGOColor.volt500)
                        .clipShape(Capsule())
                }
                .buttonStyle(NeoPressButtonStyle())
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            HangulGOIcon(kind: .search, size: 15, color: HangulGOColor.slate400)
            TextField("Cari istilah Korea, romanisasi, atau arti...", text: $session.searchQuery)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(HangulGOColor.onyx800)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)

            if !session.searchQuery.isEmpty {
                Button {
                    session.searchQuery = ""
                } label: {
                    HangulGOIcon(kind: .close, size: 13, color: HangulGOColor.slate400)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .neoStickerPill(fill: HangulGOColor.paper50, borderColor: HangulGOColor.slate200)
    }

    private func domainFilterChip(tagKey: String, label: String) -> some View {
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

    private func glossaryCard(_ card: VocabCardEntity) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(card.hangul)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(HangulGOColor.onyx800)

                    PeekableRomanizationText(
                        text: card.spokenHangul == card.hangul
                            ? card.romanization
                            : "\(card.romanization) [\(card.spokenHangul)]",
                        noRomanizationActive: noRomanizationActive,
                        font: .system(size: 12, weight: .medium, design: .monospaced),
                        color: HangulGOColor.slate500
                    )
                }

                Text(card.meaningId)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(HangulGOColor.onyx800)

                Text(card.batchimBreakdown)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(HangulGOColor.slate500)
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 8) {
                Button {
                    tts.speak(card.hangul, rate: 0.95, pitch: 1.0)
                } label: {
                    HangulGOIcon(kind: .speaker, size: 14, color: HangulGOColor.onyx800)
                        .frame(width: 34, height: 34)
                        .background(HangulGOColor.paper100)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(HangulGOColor.slate200, lineWidth: 1))
                }
                .buttonStyle(NeoPressButtonStyle())

                Button {
                    onToggleSRSDeck(card)
                } label: {
                    HStack(spacing: 4) {
                        if card.inSRSDeck {
                            HangulGOIcon(kind: .check, size: 11, color: HangulGOColor.onyx800)
                        }
                        Text(card.inSRSDeck ? "FSRS-6" : "+ FSRS")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(card.inSRSDeck ? HangulGOColor.onyx800 : HangulGOColor.slate500)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(card.inSRSDeck ? HangulGOColor.volt500.opacity(0.45) : HangulGOColor.paper100)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(card.inSRSDeck ? HangulGOColor.volt500 : HangulGOColor.slate200, lineWidth: 1))
                }
                .buttonStyle(NeoPressButtonStyle())
            }
        }
        .padding(16)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 18, shadow: .small)
    }
}
