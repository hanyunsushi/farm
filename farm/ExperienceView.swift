//
//  ExperienceView.swift
//  farm
//

import SwiftUI
import SwiftData

struct ExperienceView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Ability.sortIndex) private var abilities: [Ability]
    @Query private var settingsQuery: [UserSettings]

    @State private var birthdayDraft = Date()
    @State private var showingBirthdaySheet = false

    private var settings: UserSettings? { settingsQuery.first }
    private var totals: ExperienceTotals { ExperienceTotalsBuilder.make(settings: settings, abilities: abilities) }
    private var breakdown: (level: Int, progressInLevel: Int, neededForNext: Int) {
        ExperienceMath.breakdown(totalExperience: totals.total)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    ExperienceRingView(
                        progress: ExperienceMath.progressFraction(totalExperience: totals.total),
                        percentText: "\(ExperienceMath.percentInCurrentLevel(totalExperience: totals.total))%"
                    )
                    .padding(.top, 8)

                    VStack(spacing: 6) {
                        Text("累计经验 \(totals.total)")
                            .font(GengyunAppearance.pingFang(20, weight: .semibold))
                        Text("自增 \(totals.passive) · 能力 \(totals.ability)")
                            .font(GengyunAppearance.pingFang(15, weight: .regular))
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("等级 \(breakdown.level) · 本级 \(breakdown.progressInLevel) / \(breakdown.neededForNext)")
                            .font(GengyunAppearance.pingFang(15, weight: .medium))
                        Text("规则：每升一级，下一级所需经验比上一级多 \(ExperienceMath.segmentIncrement) 点（首段 \(ExperienceMath.baseSegment) 点）。")
                            .font(GengyunAppearance.pingFang(13, weight: .regular))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.black.opacity(0.04)))

                    birthdayCard
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(GengyunAppearance.background)
            .navigationTitle("经验")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showingBirthdaySheet) {
                NavigationStack {
                    Form {
                        Section {
                            DatePicker("生日", selection: $birthdayDraft, in: ...Date(), displayedComponents: .date)
                                .font(GengyunAppearance.pingFang(17, weight: .regular))
                        } footer: {
                            Text("保存后，自增经验按出生日至今日的日历天数 × 3 计算，并与能力经验相加。")
                                .font(GengyunAppearance.pingFang(13, weight: .regular))
                        }
                    }
                    .navigationTitle("生日")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("取消") { showingBirthdaySheet = false }
                        }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("保存") { applyBirthday() }
                        }
                    }
                }
                .presentationDetents([.medium, .large])
            }
        }
    }

    private var birthdayCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("生日与自增")
                .font(GengyunAppearance.pingFang(17, weight: .semibold))
            if let birth = settings?.birthday {
                Text("已设置：\(birth, format: .dateTime.year().month().day())")
                    .font(GengyunAppearance.pingFang(15, weight: .regular))
                    .foregroundStyle(.secondary)
            } else {
                Text("未设置生日时，每日首次进入应用自动 +3 点自增经验（可跨天补发）。")
                    .font(GengyunAppearance.pingFang(15, weight: .regular))
                    .foregroundStyle(.secondary)
            }
            Button(settings?.birthday == nil ? "填写生日" : "修改生日") {
                birthdayDraft = settings?.birthday ?? Calendar.current.date(byAdding: .year, value: -20, to: Date()) ?? Date()
                showingBirthdaySheet = true
            }
            .buttonStyle(GengyunProminentButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.black.opacity(0.04)))
    }

    private func applyBirthday() {
        let s: UserSettings
        if let existing = settings {
            s = existing
        } else {
            let created = UserSettings()
            modelContext.insert(created)
            s = created
        }
        s.birthday = Calendar.current.startOfDay(for: birthdayDraft)
        s.lastDailyGrantDayString = nil
        showingBirthdaySheet = false
    }
}

#Preview {
    ExperienceView()
        .modelContainer(for: [UserSettings.self, Ability.self, AbilityTag.self, AbilityComponent.self], inMemory: true)
}
