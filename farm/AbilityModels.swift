//
//  AbilityModels.swift
//  farm
//

import Foundation
import SwiftData

@Model
final class Ability {
    var id: UUID
    var name: String
    var sortIndex: Int

    @Relationship(deleteRule: .cascade, inverse: \AbilityTag.ability)
    var tags: [AbilityTag]

    @Relationship(deleteRule: .cascade, inverse: \AbilityComponent.ability)
    var components: [AbilityComponent]

    init(
        id: UUID = UUID(),
        name: String,
        sortIndex: Int = 0,
        tags: [AbilityTag] = [],
        components: [AbilityComponent] = []
    ) {
        self.id = id
        self.name = name
        self.sortIndex = sortIndex
        self.tags = tags
        self.components = components
    }

    var componentSum: Int {
        components.reduce(0) { $0 + $1.value }
    }
}

@Model
final class AbilityTag {
    var id: UUID
    var title: String
    /// 形如 `#RRGGBB`
    var colorHex: String
    var ability: Ability?

    init(id: UUID = UUID(), title: String, colorHex: String, ability: Ability? = nil) {
        self.id = id
        self.title = title
        self.colorHex = colorHex
        self.ability = ability
    }
}

@Model
final class AbilityComponent {
    var id: UUID
    var title: String
    var value: Int
    var sortIndex: Int
    var ability: Ability?

    init(id: UUID = UUID(), title: String, value: Int = 0, sortIndex: Int = 0, ability: Ability? = nil) {
        self.id = id
        self.title = title
        self.value = value
        self.sortIndex = sortIndex
        self.ability = ability
    }
}
