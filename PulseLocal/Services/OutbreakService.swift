import Foundation

enum OutbreakServiceError: LocalizedError {
    case invalidURL
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL: "The public-health feed address is invalid."
        case .invalidResponse: "The public-health feed returned an unexpected response."
        }
    }
}

struct OutbreakService: Sendable {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchRecentAlerts() async throws -> [HealthAlert] {
        var components = URLComponents(string: "https://www.who.int/api/news/diseaseoutbreaknews")
        components?.queryItems = [
            URLQueryItem(name: "$orderby", value: "PublicationDate desc"),
            URLQueryItem(name: "$top", value: "80")
        ]
        guard let url = components?.url else { throw OutbreakServiceError.invalidURL }

        var request = URLRequest(url: url)
        request.timeoutInterval = 20
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw OutbreakServiceError.invalidResponse
        }

        let payload = try JSONDecoder().decode(WHOResponse.self, from: data)
        let cutoff = Calendar.current.date(byAdding: .month, value: -18, to: Date()) ?? .distantPast

        return payload.value.compactMap { record in
            guard let publishedAt = ISO8601DateFormatter().date(from: record.publicationDate),
                  publishedAt >= cutoff,
                  let sourceURL = URL(string: "https://www.who.int\(record.itemDefaultURL)") else {
                return nil
            }
            return HealthAlert(
                id: record.id,
                title: record.displayTitle.cleanedHTML,
                summary: record.summary.cleanedHTML,
                advice: record.advice.cleanedHTML,
                overview: record.overview.cleanedHTML,
                publishedAt: publishedAt,
                sourceURL: sourceURL
            )
        }
    }
}

private struct WHOResponse: Decodable {
    let value: [WHORecord]
}

private struct WHORecord: Decodable {
    let id: String
    let publicationDate: String
    let itemDefaultURL: String
    let title: String
    let overrideTitle: String
    let useOverrideTitle: Bool
    let summary: String
    let advice: String
    let overview: String

    var displayTitle: String {
        useOverrideTitle && !overrideTitle.isEmpty ? overrideTitle : title
    }

    enum CodingKeys: String, CodingKey {
        case id = "Id"
        case publicationDate = "PublicationDate"
        case itemDefaultURL = "ItemDefaultUrl"
        case title = "Title"
        case overrideTitle = "OverrideTitle"
        case useOverrideTitle = "UseOverrideTitle"
        case summary = "Summary"
        case advice = "Advice"
        case overview = "Overview"
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        publicationDate = try container.decode(String.self, forKey: .publicationDate)
        itemDefaultURL = try container.decode(String.self, forKey: .itemDefaultURL)
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? "Public-health notice"
        overrideTitle = try container.decodeIfPresent(String.self, forKey: .overrideTitle) ?? ""
        useOverrideTitle = try container.decodeIfPresent(Bool.self, forKey: .useOverrideTitle) ?? false
        summary = try container.decodeIfPresent(String.self, forKey: .summary) ?? ""
        advice = try container.decodeIfPresent(String.self, forKey: .advice) ?? ""
        overview = try container.decodeIfPresent(String.self, forKey: .overview) ?? ""
    }
}

extension String {
    var cleanedHTML: String {
        replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&ndash;", with: "–")
            .replacingOccurrences(of: "&mdash;", with: "—")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
