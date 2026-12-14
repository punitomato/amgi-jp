//
//  StatsFormat.swift
//  StatsCharts
//

import Foundation
import AnkiKit

/// Shared helpers so every stats card counts the same days and formats time the same way.
enum StatsFormat {
    /// "45s", "12m", "1h 05m" — compact duration from milliseconds.
    static func duration(millis: UInt64) -> String {
        let seconds = millis / 1000
        if seconds < 60 { return "\(seconds)s" }
        let minutes = seconds / 60
        if minutes < 60 { return "\(minutes)m" }
        return "\(minutes / 60)h \(String(format: "%02d", minutes % 60))m"
    }

    /// Day offsets (0 = today, -1 = yesterday …) that belong to `period`:
    /// today plus the previous `period.days - 1` days, so a 7-day period is exactly 7 days.
    static func isInPeriod(_ day: Int, _ period: StatsPeriod) -> Bool {
        day <= 0 && abs(day) < period.days
    }

    /// Sum of every review type, including filtered-deck reviews.
    static func total(_ r: ReviewCountsAndTimes.Reviews) -> Int {
        r.learn + r.relearn + r.young + r.mature + r.filtered
    }
}
