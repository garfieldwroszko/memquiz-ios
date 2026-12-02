import SwiftUI

struct StartView: View {
    let vm: QuizViewModel
    let onStart: () -> Void
    let onResults: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Text("MemQuiz")
                .font(.largeTitle.bold())
            Text("Quiz o zarządzaniu pamięcią")
                .foregroundStyle(.secondary)

            Spacer().frame(height: 32)

            switch vm.loadState {
            case .loading:
                ProgressView("Pobieranie pytań…")

            case .error(let message):
                Text(message)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
                Button("Spróbuj ponownie") {
                    Task { await vm.loadQuestions() }
                }

            case .ready:
                Button(action: onStart) {
                    Text("Rozpocznij quiz")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }

            Button(action: onResults) {
                Text("Moje wyniki")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.large)

            Spacer()
        }
        .padding(24)
    }
}
