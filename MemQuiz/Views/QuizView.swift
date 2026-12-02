import SwiftUI

struct QuizView: View {
    let vm: QuizViewModel
    let onFinished: () -> Void

    var body: some View {
        if let question = vm.current {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Pytanie \(vm.index + 1)/\(vm.questions.count)")
                        Spacer()
                        Text("Podpowiedzi: \(vm.hintsLeft)")
                    }
                    .font(.subheadline)

                    ProgressView(value: Double(vm.index + 1), total: Double(vm.questions.count))

                    Text(question.question)
                        .font(.title2.bold())

                    if vm.hintVisible {
                        Text("Podpowiedź: \(question.hint)")
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.yellow.opacity(0.2))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }

                    ForEach(Array(question.options.enumerated()), id: \.offset) { i, option in
                        Button {
                            vm.answer(i)
                        } label: {
                            Text(option)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(backgroundColor(for: i, question: question))
                                .foregroundStyle(foregroundColor(for: i, question: question))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .buttonStyle(.plain)
                    }

                    if let selected = vm.selectedAnswer {
                        Text(selected == question.correctIndex ? "Dobrze!" : "Niestety, źle.")
                            .font(.headline)

                        Button {
                            vm.next()
                            if vm.finished { onFinished() }
                        } label: {
                            Text(vm.isLastQuestion ? "Zakończ" : "Dalej")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                    } else {
                        // Tymczasowo przycisk; później podpowiedź wywoła też potrząśnięcie telefonu.
                        Button("Pokaż podpowiedź") {
                            vm.showHint()
                        }
                        .disabled(vm.hintsLeft == 0 || vm.hintVisible)
                    }
                }
                .padding()
            }
            .navigationTitle("Quiz")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func backgroundColor(for i: Int, question: Question) -> Color {
        guard let selected = vm.selectedAnswer else { return .accentColor }
        if i == question.correctIndex { return .green }
        if i == selected { return .red }
        return Color(.systemGray5)
    }

    private func foregroundColor(for i: Int, question: Question) -> Color {
        guard let selected = vm.selectedAnswer else { return .white }
        if i == question.correctIndex || i == selected { return .white }
        return .primary
    }
}
