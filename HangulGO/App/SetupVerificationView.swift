import SwiftUI

struct SeedSummary: Decodable {
    let schemaVersion: String
    let cardsCount: Int
    let specCount: Int
    let domainsCount: Int

    private enum CodingKeys: String, CodingKey {
        case schemaVersion = "schema_version"
        case cards
        case specSentences = "spec_sentences"
        case domains
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try container.decode(String.self, forKey: .schemaVersion)
        let cards = try container.decode([AnyDecodable].self, forKey: .cards)
        let specs = try container.decode([AnyDecodable].self, forKey: .specSentences)
        let domains = try container.decode([AnyDecodable].self, forKey: .domains)
        cardsCount = cards.count
        specCount = specs.count
        domainsCount = domains.count
    }

    static func loadFromBundle() -> Result<SeedSummary, Error> {
        Result {
            guard let url = Bundle.main.url(forResource: "fintech_korean_seed", withExtension: "json") else {
                throw NSError(
                    domain: "HangulGO.Seed",
                    code: 404,
                    userInfo: [NSLocalizedDescriptionKey: "fintech_korean_seed.json not found in bundle"]
                )
            }
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(SeedSummary.self, from: data)
        }
    }
}

private struct AnyDecodable: Decodable {}

struct SetupVerificationView: View {
    private let seedResult = SeedSummary.loadFromBundle()

    var body: some View {
        ZStack {
            HangulGOColor.paper100.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .center, spacing: 12) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            HangulGOIcon(kind: .bolt, size: 14, color: HangulGOColor.volt400)
                            Text("DESIGN SYSTEM READY")
                                .font(.system(size: 10, weight: .heavy))
                                .foregroundStyle(HangulGOColor.volt400)
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(HangulGOColor.onyx800)
                        .clipShape(Capsule())

                        Text("한글GO!")
                            .font(.system(size: 32, weight: .black))
                            .foregroundStyle(HangulGOColor.onyx800)

                        Text("Step 2.2 · Neo-Brutalist Tokens, Icons & Mascots")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(HangulGOColor.onyx800.opacity(0.8))
                    }

                    Spacer()

                    MascotSyllableBotView(size: 68)
                }
                .padding(20)
                .neoStickerCard(fill: HangulGOColor.volt500)

                VStack(alignment: .leading, spacing: 8) {
                    switch seedResult {
                    case .success(let summary):
                        HStack(spacing: 6) {
                            HangulGOIcon(kind: .layers, size: 14, color: HangulGOColor.volt400)
                            Text("SEED CONTRACT v\(summary.schemaVersion)")
                                .font(.system(size: 11, weight: .heavy, design: .monospaced))
                                .foregroundStyle(HangulGOColor.volt400)
                        }

                        Text("\(summary.cardsCount) FinTech Cards · \(summary.specCount) Spec Sentences · \(summary.domainsCount) Domains")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(HangulGOColor.paper50)

                    case .failure(let error):
                        Text("Seed Error")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(HangulGOColor.volt400)

                        Text(error.localizedDescription)
                            .font(.system(size: 13))
                            .foregroundStyle(HangulGOColor.paper50)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .neoStickerCard(fill: HangulGOColor.onyx800, cornerRadius: 20)

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("VECTOR ICON SET")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(HangulGOColor.popViolet)

                        Text("\(HangulGOIconKind.allCases.count) Custom 2px-Stroke Icons Loaded")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(HangulGOColor.onyx800)
                    }
                    Spacer()
                    MascotBatchimStackView(size: 48)
                }
                .padding(16)
                .neoStickerCard(fill: HangulGOColor.paper50, cornerRadius: 18, shadow: .small)

                Spacer()
            }
            .padding(20)
        }
    }
}

#Preview {
    SetupVerificationView()
}
