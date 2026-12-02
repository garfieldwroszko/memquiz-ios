import SwiftUI

struct ResultsView: View {
    let results: [QuizResult]
    let onBack: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let last = results.last {
                Text("Ostatni quiz")
                    .font(.headline)
                Text("\(last.score)/\(last.total) (\(last.percent)%)")
                    .font(.largeTitle.bold())

                Text("Postępy (ostatnie podejścia)")
                    .font(.headline)
                ProgressChartView(results: results)
                    .frame(height: 220)

                Text("Historia")
                    .font(.headline)

                List(Array(results.reversed())) { result in
                    HStack {
                        Text(result.date.formatted(date: .numeric, time: .shortened))
                        Spacer()
                        Text("\(result.score)/\(result.total)")
                    }
                }
                .listStyle(.plain)
            } else {
                Text("Nie masz jeszcze żadnych wyników. Rozwiąż pierwszy quiz!")
                Spacer()
            }

            Button(action: onBack) {
                Text("Powrót do menu")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
        }
        .padding()
        .navigationTitle("Wyniki")
    }
}
