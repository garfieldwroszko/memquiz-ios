import SwiftUI

enum Route: Hashable {
    case quiz
    case results
}

/// Główny widok: nawigacja między ekranami Start, Quiz i Wyniki.
struct ContentView: View {
    @State private var vm = QuizViewModel()
    @State private var path: [Route] = []

    var body: some View {
        NavigationStack(path: $path) {
            StartView(
                vm: vm,
                onStart: {
                    vm.startQuiz()
                    path.append(.quiz)
                },
                onResults: { path.append(.results) }
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .quiz:
                    QuizView(vm: vm, onFinished: {
                        path = [.results] // po quizie "wstecz" wraca do menu
                    })
                case .results:
                    ResultsView(results: vm.results, onBack: {
                        path.removeAll()
                    })
                }
            }
        }
        .task {
            await vm.loadQuestions()
        }
    }
}

#Preview {
    ContentView()
}
