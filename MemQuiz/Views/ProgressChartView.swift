import DGCharts
import SwiftUI
import UIKit

/// Wykres słupkowy postępów (DGCharts, zewnętrzna biblioteka – wymaganie b).
/// Oś X: numer podejścia, oś Y: % poprawnych odpowiedzi.
/// DGCharts to widok UIKit, więc osadzamy go w SwiftUI przez UIViewRepresentable.
struct ProgressChartView: UIViewRepresentable {
    let results: [QuizResult]

    /// Ile ostatnich podejść pokazujemy na wykresie.
    private static let maxBars = 10

    func makeUIView(context: Context) -> BarChartView {
        let chart = BarChartView()
        chart.chartDescription.enabled = false
        chart.legend.enabled = false
        chart.isUserInteractionEnabled = false
        chart.fitBars = true
        chart.noDataText = "Brak wyników"

        chart.rightAxis.enabled = false

        let leftAxis = chart.leftAxis
        leftAxis.axisMinimum = 0
        leftAxis.axisMaximum = 100
        leftAxis.granularity = 25
        leftAxis.setLabelCount(5, force: true)
        leftAxis.valueFormatter = PercentAxisFormatter()

        let xAxis = chart.xAxis
        xAxis.labelPosition = .bottom
        xAxis.granularity = 1
        xAxis.drawGridLinesEnabled = false
        xAxis.valueFormatter = AttemptAxisFormatter()

        return chart
    }

    func updateUIView(_ chart: BarChartView, context: Context) {
        let recent = Array(results.suffix(Self.maxBars))
        let firstAttempt = results.count - recent.count + 1

        var entries: [BarChartDataEntry] = []
        for (i, result) in recent.enumerated() {
            entries.append(BarChartDataEntry(x: Double(firstAttempt + i), y: Double(result.percent)))
        }

        let dataSet = BarChartDataSet(entries: entries, label: "Wynik")
        dataSet.setColor(UIColor.tintColor)
        dataSet.valueTextColor = .label
        dataSet.valueFont = .systemFont(ofSize: 11)
        dataSet.valueFormatter = PercentValueFormatter()

        let data = BarChartData(dataSet: dataSet)
        data.barWidth = 0.6

        chart.data = data
        chart.leftAxis.labelTextColor = .label
        chart.xAxis.labelTextColor = .label
        chart.xAxis.setLabelCount(max(entries.count, 1), force: false)
        chart.notifyDataSetChanged()
    }
}

// MARK: - Formatowanie etykiet

/// Oś Y: "0%", "25%", ...
private final class PercentAxisFormatter: NSObject, AxisValueFormatter {
    func stringForValue(_ value: Double, axis: AxisBase?) -> String {
        "\(Int(value))%"
    }
}

/// Oś X: "#1", "#2", ...
private final class AttemptAxisFormatter: NSObject, AxisValueFormatter {
    func stringForValue(_ value: Double, axis: AxisBase?) -> String {
        "#\(Int(value))"
    }
}

/// Wartość nad słupkiem: "60%"
private final class PercentValueFormatter: NSObject, ValueFormatter {
    func stringForValue(
        _ value: Double,
        entry: ChartDataEntry,
        dataSetIndex: Int,
        viewPortHandler: ViewPortHandler?
    ) -> String {
        "\(Int(value))%"
    }
}
