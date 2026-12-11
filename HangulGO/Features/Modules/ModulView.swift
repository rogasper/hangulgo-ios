import SwiftUI

private struct CurriculumModuleItem: Identifiable {
    let mode: Int
    let tag: String
    let title: String
    let description: String
    let accentFill: Color
    let accentText: Color

    var id: Int { mode }
}

struct ModulView: View {
    let session: AppSessionState

    private let modules: [CurriculumModuleItem] = [
        CurriculumModuleItem(
            mode: 1,
            tag: "INTERLEAVED · g = 0.67",
            title: "Perakit Suku Kata & Retrieval Batchim",
            description: "Merakit C+V+Batchim dengan blueprint geometris serta tes aktif pergeseran bunyi liaison.",
            accentFill: HangulGOColor.volt500,
            accentText: HangulGOColor.onyx800
        ),
        CurriculumModuleItem(
            mode: 2,
            tag: "HVPT · g = 0.94",
            title: "Multi-Voice Minimal Pair Ear Drill",
            description: "Latihan persepsi 4 profil suara dengan kartu aturan artikulasi fonetik eksplisit.",
            accentFill: HangulGOColor.popViolet,
            accentText: HangulGOColor.paper50
        ),
        CurriculumModuleItem(
            mode: 3,
            tag: "SCAFFOLDING FADING",
            title: "Spec Deconstructor (Worked -> Cloze)",
            description: "Transisi bertahap dari contoh kode warna ke soal isian partikel dengan meter cakupan 95%+.",
            accentFill: HangulGOColor.popSky,
            accentText: HangulGOColor.onyx800
        ),
        CurriculumModuleItem(
            mode: 4,
            tag: "BLOCKED DOMAIN DECKS",
            title: "Dikte & Susun Blok per Topik Kerja",
            description: "Kosakata dikelompokkan per sub-domain (Remittance, Ledger, API) untuk mencegah interferensi.",
            accentFill: HangulGOColor.popCoral,
            accentText: HangulGOColor.paper50
        )
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 14) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("EVIDENCE-BASED CURRICULUM")
                        .font(.system(size: 10, weight: .heavy))
                        .foregroundStyle(HangulGOColor.volt400)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(HangulGOColor.onyx800)
                        .clipShape(Capsule())

                    Text("4 Modul Latihan Berbasis Riset")
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundStyle(HangulGOColor.onyx800)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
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

                VStack(spacing: 12) {
                    ForEach(modules) { item in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(item.tag)
                                    .font(.system(size: 9, weight: .heavy))
                                    .foregroundStyle(item.accentText)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(item.accentFill)
                                    .clipShape(Capsule())
                                    .overlay(Capsule().stroke(HangulGOColor.onyx800, lineWidth: 1))

                                Spacer()

                                Button {
                                    session.openStudy(mode: item.mode)
                                } label: {
                                    HStack(spacing: 4) {
                                        Text("Mulai")
                                            .font(.system(size: 10, weight: .heavy))
                                            .foregroundStyle(HangulGOColor.volt400)
                                        HangulGOIcon(kind: .arrowRight, size: 12, color: HangulGOColor.volt400)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(HangulGOColor.onyx800)
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(NeoPressButtonStyle())
                            }

                            Text(item.title)
                                .font(.system(size: 15, weight: .heavy))
                                .foregroundStyle(HangulGOColor.onyx800)

                            Text(item.description)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(HangulGOColor.slate500)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(14)
                        .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 24)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 108)
        }
        .background(HangulGOColor.paper100)
    }
}
