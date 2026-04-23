//
//  ExperienceTotals.swift
//  farm
//

import Foundation

struct ExperienceTotals {
    let passive: Int
    let ability: Int

    var total: Int { max(0, passive) + max(0, ability) }
}

enum ExperienceTotalsBuilder {
    static func make(settings: UserSettings?, abilities: [Ability]) -> ExperienceTotals {
        let p = settings.map { PassiveExperienceService.passiveTotal(settings: $0) } ?? 0
        let a = abilities.reduce(0) { $0 + $1.componentSum }
        return ExperienceTotals(passive: p, ability: a)
    }
}
