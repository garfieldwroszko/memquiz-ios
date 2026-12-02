import Foundation
import Observation

/// Stan pobierania pytań (ekran Start).
enum LoadState: Equatable {
    case loading
    case ready
    case error(String)
}

@MainActor
@Observable
final class QuizViewModel {
    static let questionsPerQuiz = 10
    static let maxHints = 3

    // Pobieranie i historia
    private(set) var loadState: LoadState = .loading
    private(set) var results: [QuizResult] = []

    // Stan trwającego quizu
    private(set) var questions: [Question] = []
    private(set) var index = 0
    private(set) var score = 0
    private(set) var hintsLeft = QuizViewModel.maxHints
    private(set) var hintVisible = false
    private(set) var selectedAnswer: Int? = nil
    private(set) var finished = false

    @ObservationIgnored private var allQuestions: [Question] = []
    @ObservationIgnored private let storage = ResultsStorage()

    var current: Question? {
        questions.indices.contains(index) ? questions[index] : nil
    }

    var isLastQuestion: Bool {
        index == questions.count - 1
    }

    init() {
        results = storage.load()
    }

    func loadQuestions() async {
        loadState = .loading
        do {
            allQuestions = try await QuestionAPI.fetchQuestions()
            loadState = .ready
        } catch {
            loadState = .error("Nie udało się pobrać pytań. Sprawdź połączenie z internetem.")
        }
    }

    func startQuiz() {
        questions = Array(allQuestions.shuffled().prefix(Self.questionsPerQuiz))
        index = 0
        score = 0
        hintsLeft = Self.maxHints
        hintVisible = false
        selectedAnswer = nil
        finished = false
    }

    func answer(_ answerIndex: Int) {
        guard let question = current, selectedAnswer == nil else { return }
        selectedAnswer = answerIndex
        if answerIndex == question.correctIndex {
            score += 1
        }
    }

    /// Wywoływane przyciskiem, a później także potrząśnięciem telefonu.
    func showHint() {
        guard !hintVisible, hintsLeft > 0, selectedAnswer == nil else { return }
        hintVisible = true
        hintsLeft -= 1
    }

    func next() {
        guard selectedAnswer != nil else { return }
        if isLastQuestion {
            storage.save(QuizResult(date: .now, score: score, total: questions.count))
            results = storage.load()
            finished = true
        } else {
            index += 1
            selectedAnswer = nil
            hintVisible = false
        }
    }
}
