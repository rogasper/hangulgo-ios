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
    private let volt500 = Color(red: 217 / 255, green: 249 / 255, blue: 61 / 255)
    private let volt400 = Color(red: 226 / 255, green: 255 / 255, blue: 84 / 255)
    private let onyx800 = Color(red: 28 / 255, green: 29 / 255, blue: 33 / 255)
    private let paper100 = Color(red: 247 / 255, green: 248 / 255, blue: 250 / 255)
    private let popViolet = Color(red: 155 / 255, green: 123 / 255, blue: 255 / 255)

    private let seedResult = SeedSummary.loadFromBundle()

    var body: some View {
        ZStack {
            paper100.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("한글GO!")
                        .font(.system(size: 32, weight: .black))
                        .foregroundStyle(onyx800)

                    Text("iOS Setup Ready (Phase 1)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(onyx800)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(volt500)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .stroke(onyx800, lineWidth: 2)
                )

                VStack(alignment: .leading, spacing: 8) {
                    switch seedResult {
                    case .success(let summary):
                        Text("SEED CONTRACT v\(summary.schemaVersion)")
                            .font(.system(size: 11, weight: .heavy, design: .monospaced))
                            .foregroundStyle(volt400)

                        Text("\(summary.cardsCount) FinTech Cards · \(summary.specCount) Spec Sentences · \(summary.domainsCount) Domains")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color.white)

                    case .failure(let error):
                        Text("Seed Error")
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundStyle(volt400)

                        Text(error.localizedDescription)
                            .font(.system(size: 13))
                            .foregroundStyle(Color.white)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(onyx800)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(onyx800, lineWidth: 2)
                )

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("BUNDLE IDENTIFIER")
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundStyle(popViolet)

                        Text(Bundle.main.bundleIdentifier ?? "com.hangulgo.app")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundStyle(onyx800)
                    }
                    Spacer()
                }
                .padding(16)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(onyx800, lineWidth: 2)
                )

                Spacer()
            }
            .padding(20)
        }
    }
}

#Preview {
    SetupVerificationView()
}
