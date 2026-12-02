import Foundation

/// Zapis historii wyników w UserDefaults (jako JSON).
struct ResultsStorage {
    private let key = "results"
    private let defaults = UserDefaults.standard

    func load() -> [QuizResult] {
        guard let data = defaults.data(forKey: key),
              let results = try? JSONDecoder().decode([QuizResult].self, from: data)
        else { return [] }
        return results
    }

    func save(_ result: QuizResult) {
        let all = load() + [result]
        if let data = try? JSONEncoder().encode(all) {
            defaults.set(data, forKey: key)
        }
    }
}
