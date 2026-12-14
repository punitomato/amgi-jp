//
//  StudyTimeChart.swift
//  StatsCharts
//

public import SwiftUI
import Theme
import UI
import Charts
public import AnkiKit

/// Minutes spent studying per day, with total / average / longest-day summary.
public struct StudyTimeChart: View {
    let reviews: ReviewCountsAndTimes
    let period: StatsPeriod

    public init(reviews: ReviewCountsAndTimes, period: StatsPeriod) {
        self.reviews = reviews
        self.period = period
    }

    @Environment(\.palette) private var palette

    private struct Entry: Identifiable {
        var id: Int { day }
        let day: Int
        let minutes: Double
        let millis: UInt64
    }

    private var entries: [Entry] {
        var result: [Entry] = []
        for (day, t) in reviews.time where StatsFormat.isInPeriod(day, period) {
            let ms = UInt64(max(StatsFormat.total(t), 0))
            guard ms > 0 else { continue }
            result.append(Entry(day: day, minutes: Double(ms) / 60_000, millis: ms))
        }
        return result.sorted { $0.day < $1.day }
    }

    public var body: some View {
        let entries = self.entries
        let totalMillis = entries.reduce(UInt64(0)) { $0 + $1.millis }
        let avgMillis = entries.isEmpty ? 0 : totalMillis / UInt64(entries.count)
        let longest = entries.map(\.millis).max() ?? 0

        AmgiCard(
            background: .surface,
            cornerRadius: AmgiRadius.inset,
            contentInsets: EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
        ) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Study time", bundle: .module).amgiFont(.bodyEmphasis)

                if entries.isEmpty {
                    Text("No review data", bundle: .module)
                        .foregroundStyle(palette.textSecondary)
                        .frame(height: 160)
                } else {
                    Chart(entries) { entry in
                        BarMark(
                            x: .value(L("Day"), entry.day),
                            y: .value(L("Minutes"), entry.minutes)
                        )
                        .foregroundStyle(palette.cardStateLearning)
                        .accessibilityLabel(ChartSpeech.day(entry.day))
                        .accessibilityValue(StatsFormat.duration(millis: entry.millis))
                    }
                    .chartXAxis {
                        AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                            AxisGridLine()
                            AxisValueLabel()
                        }
                    }
                    .frame(height: 160)
                }

                HStack(spacing: 16) {
                    footerItem(L("Total time"), value: StatsFormat.duration(millis: totalMillis))
                    footerItem(L("Avg per study day"), value: StatsFormat.duration(millis: avgMillis))
                    footerItem(L("Longest day"), value: StatsFormat.duration(millis: longest))
                }
            }
        }
    }

    private func footerItem(_ label: String, value: String) -> some View {
        VStack(spacing: 2) {
            Text(value).amgiFont(.captionBold).monospacedDigit()
            Text(label)
                .amgiFont(.caption)
                .foregroundStyle(palette.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}
