//
//  ContentView.swift
//  farm
//
//  Created by 嚻 Hinaw on 2026/4/12.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query private var settingsQuery: [UserSettings]
    @Binding var importPayload: AbilitySharePayload?

    /// 中间项为总览，并作为默认首页。
    @State private var selectedTab = 1
    @State private var didBootstrapSettings = false

    var body: some View {
        TabView(selection: $selectedTab) {
            ExperienceView()
                .tabItem { Label("经验", systemImage: "chart.bar.fill") }
                .tag(0)

            OverviewView()
                .tabItem { Label("总览", systemImage: "rectangle.grid.2x2.fill") }
                .tag(1)

            AbilitiesView(importPayload: $importPayload)
                .tabItem { Label("能力", systemImage: "leaf.fill") }
                .tag(2)
        }
        .tint(GengyunAppearance.accentBlue)
        .font(GengyunAppearance.pingFang(17, weight: .regular))
        .onAppear(perform: bootstrapSettingsIfNeeded)
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { grantDailyIfNeeded() }
        }
        .onChange(of: settingsQuery.count) { _, _ in grantDailyIfNeeded() }
        .onChange(of: importPayload) { _, payload in
            if payload != nil { selectedTab = 2 }
        }
    }

    private func bootstrapSettingsIfNeeded() {
        guard !didBootstrapSettings else { return }
        didBootstrapSettings = true
        var fd = FetchDescriptor<UserSettings>()
        fd.fetchLimit = 1
        let hasAny = ((try? modelContext.fetch(fd)) ?? []).isEmpty == false
        if !hasAny {
            modelContext.insert(UserSettings())
        }
    }

    private func grantDailyIfNeeded() {
        guard let s = settingsQuery.first else { return }
        PassiveExperienceService.applyDailyGrantsIfNeeded(settings: s)
    }
}

#Preview {
    ContentView(importPayload: .constant(nil))
        .modelContainer(for: [UserSettings.self, Ability.self, AbilityTag.self, AbilityComponent.self], inMemory: true)
}
