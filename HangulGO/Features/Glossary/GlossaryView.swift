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
            VStack(spacing: 14) {
                headerSection

                VStack(spacing: 12) {
                    searchBar

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            domainFilterChip(tagKey: "ALL", label: "#Semua_Domain")
                            ForEach(session.seedPayload?.domains ?? []) { domain in
                                domainFilterChip(tagKey: domain.tagKey, label: domain.chipLabel)
                            }
                        }
                        .padding(.vertical, 2)
                    }

                    VStack(spacing: 10) {
                        ForEach(filteredCards, id: \.cardId) { card in
                            glossaryCard(card)
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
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
            VStack(alignment: .leading, spacing: 6) {
                Text("FINTECH GLOSSARY & FSRS-6")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(HangulGOColor.volt400)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(HangulGOColor.onyx800)
                    .clipShape(Capsule())

                Text("Blocked Domain Glossary")
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundStyle(HangulGOColor.onyx800)
            }

            Spacer()

            HStack(spacing: 6) {
                Button {
                    showAddSheet = true
                } label: {
                    Text("+ Tambah")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 8)
                        .neoStickerPill(fill: HangulGOColor.paper50, borderColor: HangulGOColor.onyx800, borderWidth: 2, shadow: .small)
                }
                .buttonStyle(NeoPressButtonStyle())

                Button {
                    session.openStudy(mode: 3)
                } label: {
                    Text("Spec Fading")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(HangulGOColor.volt400)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 8)
                        .background(HangulGOColor.onyx800)
                        .clipShape(Capsule())
                }
                .buttonStyle(NeoPressButtonStyle())
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 16)
        .background(
            LinearGradient(
                colors: [HangulGOColor.volt500, HangulGOColor.paper100],
                startPoint: .top,
                endPoint: .bottom
            )
        )
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 0,
                bottomLeadingRadius: 24,
                bottomTrailingRadius: 24,
                topTrailingRadius: 0
            )
        )
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            HangulGOIcon(kind: .search, size: 15, color: HangulGOColor.onyx800)
            TextField("Cari istilah Korea, romanisasi, atau arti...", text: $session.searchQuery)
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

    private func domainFilterChip(tagKey: String, label: String) -> some View {
        let active = session.activeDomainTag == tagKey
        return Button {
            session.activeDomainTag = tagKey
        } label: {
            Text(label)
                .font(.system(size: 10, weight: .heavy))
                .foregroundStyle(HangulGOColor.onyx800)
                .padding(.horizontal, 11)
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

    private func glossaryCard(_ card: VocabCardEntity) -> some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(card.hangul)
                        .font(.system(size: 19, weight: .black))
                        .foregroundStyle(HangulGOColor.onyx800)

                    PeekableRomanizationText(
                        text: card.spokenHangul == card.hangul
                            ? card.romanization
                            : "\(card.romanization) [\(card.spokenHangul)]",
                        noRomanizationActive: noRomanizationActive,
                        font: .system(size: 12, weight: .bold, design: .monospaced),
                        color: HangulGOColor.popViolet
                    )
                }

                Text(card.meaningId)
                    .font(.system(size: 13, weight: .heavy))
                    .foregroundStyle(HangulGOColor.onyx800)

                Text(card.batchimBreakdown)
                    .font(.system(size: 11, weight: .medium))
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
                        .overlay(Circle().stroke(HangulGOColor.onyx800, lineWidth: 2))
                }
                .buttonStyle(NeoPressButtonStyle())

                Button {
                    onToggleSRSDeck(card)
                } label: {
                    HStack(spacing: 4) {
                        if card.inSRSDeck {
                            HangulGOIcon(kind: .check, size: 11, color: HangulGOColor.onyx800)
                        }
                        Text(card.inSRSDeck ? "Di FSRS-6" : "+ FSRS-6")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(card.inSRSDeck ? HangulGOColor.onyx800 : HangulGOColor.paper50)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(card.inSRSDeck ? HangulGOColor.volt500 : HangulGOColor.onyx800)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 2))
                }
                .buttonStyle(NeoPressButtonStyle())
            }
        }
        .padding(13)
        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 18, shadow: .small)
    }
}
