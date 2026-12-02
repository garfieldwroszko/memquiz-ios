import Foundation

/// Jedno pytanie z pliku questions.json.
/// Pole "correct" to indeks (dla "choice") albo true/false (dla "truefalse"),
/// dlatego dekodujemy je ręcznie i zamieniamy na wspólny `correctIndex`.
nonisolated struct Question: Decodable, Identifiable, Sendable {
    let id: Int
    let type: String
    let question: String
    let answers: [String]?
    let hint: String
    /// Indeks poprawnej odpowiedzi w `options`. Dla prawda/fałsz: 0 = Prawda, 1 = Fałsz.
    let correctIndex: Int

    var isTrueFalse: Bool { type == "truefalse" }

    /// Odpowiedzi do wyświetlenia.
    var options: [String] {
        isTrueFalse ? ["Prawda", "Fałsz"] : (answers ?? [])
    }

    private enum CodingKeys: String, CodingKey {
        case id, type, question, answers, correct, hint
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(Int.self, forKey: .id)
        type = try c.decode(String.self, forKey: .type)
        question = try c.decode(String.self, forKey: .question)
        answers = try c.decodeIfPresent([String].self, forKey: .answers)
        hint = try c.decode(String.self, forKey: .hint)

        if type == "truefalse" {
            let value = try c.decode(Bool.self, forKey: .correct)
            correctIndex = value ? 0 : 1
        } else {
            correctIndex = try c.decode(Int.self, forKey: .correct)
        }
    }
}

/// Wynik jednego podejścia do quizu, zapisywany lokalnie.
nonisolated struct QuizResult: Codable, Identifiable, Sendable {
    let date: Date
    let score: Int
    let total: Int

    var id: Date { date }
    var percent: Int { total == 0 ? 0 : score * 100 / total }
}
