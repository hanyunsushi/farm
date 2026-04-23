//
//  PassiveExperienceService.swift
//  farm
//

import Foundation

enum PassiveExperienceService {
    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar.current
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone.current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    /// 根据生日计算「自出生日起至今日」的日历天数 × 3。
    static func passiveFromBirthday(_ birthday: Date, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: birthday)
        let end = calendar.startOfDay(for: Date())
        let days = calendar.dateComponents([.day], from: start, to: end).day ?? 0
        return max(0, days) * 3
    }

    static func passiveTotal(settings: UserSettings, calendar: Calendar = .current) -> Int {
        if let birth = settings.birthday {
            return passiveFromBirthday(birth, calendar: calendar)
        }
        return max(0, settings.orphanPassiveExperience)
    }

    /// 无生日时：按跨越的自然日数补发每日 3 点，并更新上次结算日。
    static func applyDailyGrantsIfNeeded(settings: UserSettings, calendar: Calendar = .current) {
        guard settings.birthday == nil else { return }

        let today = dayFormatter.string(from: Date())
        if settings.lastDailyGrantDayString == today { return }

        if let last = settings.lastDailyGrantDayString,
           let lastDate = dayFormatter.date(from: last)
        {
            let start = calendar.startOfDay(for: lastDate)
            let end = calendar.startOfDay(for: Date())
            let days = calendar.dateComponents([.day], from: start, to: end).day ?? 0
            if days > 0 {
                settings.orphanPassiveExperience += days * 3
            }
        } else {
            settings.orphanPassiveExperience += 3
        }

        settings.lastDailyGrantDayString = today
    }
}
