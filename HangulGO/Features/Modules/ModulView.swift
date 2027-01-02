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
            tag: "Mode 1 · Huruf & Blok",
            title: "Hafal, Tulis & Rakit Hangul",
            description: "Hafal 1-per-1 dengan kanvas tulis sentuh 3x, rakit 100% suku kata, dan tes geser bunyi.",
            accentFill: HangulGOColor.volt500.opacity(0.35),
            accentText: HangulGOColor.onyx800
        ),
        CurriculumModuleItem(
            mode: 2,
            tag: "Mode 2 · HVPT Audio",
            title: "Minimal Pair Ear Drill",
            description: "Latihan persepsi 4 profil suara dengan kartu aturan artikulasi fonetik eksplisit.",
            accentFill: HangulGOColor.popViolet.opacity(0.12),
            accentText: HangulGOColor.popViolet
        ),
        CurriculumModuleItem(
            mode: 3,
            tag: "Mode 3 · Scaffolding Fading",
            title: "Spec Deconstructor",
            description: "Transisi bertahap dari contoh kode warna ke soal isian partikel dengan cakupan 95%+.",
            accentFill: HangulGOColor.popSky.opacity(0.14),
            accentText: HangulGOColor.onyx800
        ),
        CurriculumModuleItem(
            mode: 4,
            tag: "Mode 4 · Blocked Domain",
            title: "Dikte & Susun Blok Kerja",
            description: "Kosakata dikelompokkan per sub-domain (Remittance, Ledger, API) agar tidak tertukar.",
            accentFill: HangulGOColor.popCoral.opacity(0.12),
            accentText: HangulGOColor.popCoral
        )
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Modul Latihan")
                        .font(.system(size: 22, weight: .black))
                        .foregroundStyle(HangulGOColor.onyx800)
                        .tracking(-0.4)
                    Text("Pilih satu fokus latihan sesuai target belajarmu")
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(HangulGOColor.slate500)
                }

                VStack(spacing: 12) {
                    ForEach(modules) { item in
                        Button {
                            session.openStudy(mode: item.mode)
                        } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(item.tag)
                                        .font(.system(size: 10, weight: .semibold))
                                        .foregroundStyle(item.accentText)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(item.accentFill)
                                        .clipShape(Capsule())

                                    Spacer()

                                    HangulGOIcon(kind: .arrowRight, size: 14, color: HangulGOColor.onyx800)
                                        .frame(width: 32, height: 32)
                                        .background(HangulGOColor.paper100)
                                        .clipShape(Circle())
                                }

                                Text(item.title)
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundStyle(HangulGOColor.onyx800)

                                Text(item.description)
                                    .font(.system(size: 12, weight: .regular))
                                    .foregroundStyle(HangulGOColor.slate500)
                                    .multilineTextAlignment(.leading)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(18)
                            .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 20, shadow: .small)
                        }
                        .buttonStyle(NeoPressButtonStyle())
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 108)
        }
        .background(HangulGOColor.paper100)
    }
}
