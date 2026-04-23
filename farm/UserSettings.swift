//
//  UserSettings.swift
//  farm
//

import Foundation
import SwiftData

@Model
final class UserSettings {
    var id: UUID
    /// 设置后，自增经验按「出生日至今日」日历天数 × 3 计算（与每日 +3 规则一致，且不重复累计）。
    var birthday: Date?
    /// 未填写生日时：通过每日首次进入应用结算 +3（可跨天补发）。
    var orphanPassiveExperience: Int
    /// `yyyy-MM-dd`，仅无生日时使用。
    var lastDailyGrantDayString: String?

    init(
        id: UUID = UUID(),
        birthday: Date? = nil,
        orphanPassiveExperience: Int = 0,
        lastDailyGrantDayString: String? = nil
    ) {
        self.id = id
        self.birthday = birthday
        self.orphanPassiveExperience = orphanPassiveExperience
        self.lastDailyGrantDayString = lastDailyGrantDayString
    }
}
