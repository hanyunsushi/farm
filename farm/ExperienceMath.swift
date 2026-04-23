//
//  ExperienceMath.swift
//  farm
//

import Foundation

/// 升级规则：从等级 L 升到 L+1 所需经验为 `baseSegment + 7 * (L - 1)`，等级从 1 开始。
enum ExperienceMath {
    /// L1→L2 所需段长；之后每段比上一段多 7。
    static let baseSegment = 10
    static let segmentIncrement = 7

    /// 从当前等级升到下一等级所需经验（本级进度条总量）。
    static func requirementForNextLevel(currentLevel: Int) -> Int {
        max(1, baseSegment + segmentIncrement * (currentLevel - 1))
    }

    /// 由总经验推算等级、本级已积累、本级所需。
    static func breakdown(totalExperience: Int) -> (level: Int, progressInLevel: Int, neededForNext: Int) {
        var remaining = max(0, totalExperience)
        var level = 1
        while true {
            let need = requirementForNextLevel(currentLevel: level)
            if remaining < need {
                return (level, remaining, need)
            }
            remaining -= need
            level += 1
        }
    }

    static func progressFraction(totalExperience: Int) -> Double {
        let b = breakdown(totalExperience: totalExperience)
        guard b.neededForNext > 0 else { return 0 }
        return min(1, Double(b.progressInLevel) / Double(b.neededForNext))
    }

    static func percentInCurrentLevel(totalExperience: Int) -> Int {
        Int((progressFraction(totalExperience: totalExperience) * 100).rounded(.down))
    }
}
