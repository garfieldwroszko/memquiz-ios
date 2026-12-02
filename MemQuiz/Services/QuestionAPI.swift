import Foundation
import Alamofire

/// Pobieranie pytań z GitHuba przez Alamofire (zewnętrzna biblioteka, wymaganie b).
nonisolated enum QuestionAPI {
    static let url = "https://raw.githubusercontent.com/garfieldwroszko/memguiz-data/refs/heads/main/questions.json"

    static func fetchQuestions() async throws -> [Question] {
        try await AF.request(url)
            .validate()
            .serializingDecodable([Question].self)
            .value
    }
}
