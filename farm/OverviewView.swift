//
//  OverviewView.swift
//  farm
//

import SwiftUI
import SwiftData

struct OverviewView: View {
    @Query(sort: \Ability.sortIndex) private var abilities: [Ability]
    @Query private var settingsQuery: [UserSettings]

    private var settings: UserSettings? { settingsQuery.first }
    private var totals: ExperienceTotals { ExperienceTotalsBuilder.make(settings: settings, abilities: abilities) }
    private var breakdown: (level: Int, progressInLevel: Int, neededForNext: Int) {
        ExperienceMath.breakdown(totalExperience: totals.total)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    headerCard
                    statsRow
                    abilitiesSection
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 16)
            }
            .background(GengyunAppearance.background)
            .navigationTitle("总览")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var headerCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("耕耘")
                .font(GengyunAppearance.pingFang(13, weight: .medium))
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Lv.\(breakdown.level)")
                    .font(GengyunAppearance.pingFang(34, weight: .semibold))
                Text("总经验 \(totals.total)")
                    .font(GengyunAppearance.pingFang(17, weight: .regular))
                    .foregroundStyle(.secondary)
            }
            Text("本级 \(breakdown.progressInLevel) / \(breakdown.neededForNext)")
                .font(GengyunAppearance.pingFang(15, weight: .regular))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.black.opacity(0.04)))
    }

    private var statsRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("经验构成")
                .font(GengyunAppearance.pingFang(17, weight: .semibold))
            HStack {
                statCell(title: "自增", value: totals.passive)
                Spacer()
                statCell(title: "能力", value: totals.ability)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Color.black.opacity(0.08)))
        }
    }

    private func statCell(title: String, value: Int) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(GengyunAppearance.pingFang(14, weight: .medium))
                .foregroundStyle(.secondary)
            Text("\(value)")
                .font(GengyunAppearance.pingFang(22, weight: .semibold))
        }
    }

    private var abilitiesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("能力贡献")
                .font(GengyunAppearance.pingFang(17, weight: .semibold))
            if abilities.isEmpty {
                Text("暂无能力，请在「能力」页添加。")
                    .font(GengyunAppearance.pingFang(15, weight: .regular))
                    .foregroundStyle(.secondary)
            } else {
                let ranked = abilities.sorted { $0.componentSum > $1.componentSum }
                ForEach(ranked, id: \.id) { ability in
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(ability.name)
                                .font(GengyunAppearance.pingFang(17, weight: .medium))
                            if !ability.tags.isEmpty {
                                HStack(spacing: 6) {
                                    ForEach(ability.tags, id: \.id) { tag in
                                        Text(tag.title)
                                            .font(GengyunAppearance.pingFang(12, weight: .medium))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color(hex: tag.colorHex).opacity(0.18))
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                        Spacer()
                        Text("\(ability.componentSum)")
                            .font(GengyunAppearance.pingFang(17, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 8)
                    Divider().opacity(0.35)
                }
            }
        }
    }
}

#Preview {
    OverviewView()
        .modelContainer(for: [UserSettings.self, Ability.self, AbilityTag.self, AbilityComponent.self], inMemory: true)
}
