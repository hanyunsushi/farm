//
//  AbilitiesView.swift
//  farm
//

import SwiftUI
import SwiftData
import UIKit

struct AbilitiesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Ability.sortIndex) private var abilities: [Ability]
    @Binding var importPayload: AbilitySharePayload?

    @State private var selectedAbilityID: UUID?
    @State private var showingAddAbility = false
    @State private var newAbilityName = ""
    @State private var importAlertMessage: String?

    var body: some View {
        NavigationSplitView {
            List(selection: $selectedAbilityID) {
                Section {
                    ForEach(abilities, id: \.id) { ability in
                        abilityRow(ability)
                            .tag(ability.id as UUID?)
                    }
                    .onDelete(perform: deleteAbilities)
                } header: {
                    Text("能力")
                } footer: {
                    Text("左侧选择能力，右侧编辑细分与标签；所有细分数值之和计入总经验。")
                        .font(GengyunAppearance.pingFang(13, weight: .regular))
                }
            }
            .navigationTitle("能力")
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        newAbilityName = ""
                        showingAddAbility = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("新建能力")
                    Menu {
                        Button("从剪贴板导入") { importFromPasteboard() }
                    } label: {
                        Image(systemName: "square.and.arrow.down")
                    }
                    .accessibilityLabel("导入")
                }
            }
        } detail: {
            NavigationStack {
                if let id = selectedAbilityID, let ability = abilities.first(where: { $0.id == id }) {
                    AbilityDetailView(ability: ability)
                } else {
                    ContentUnavailableView("选择一项能力", systemImage: "leaf", description: Text("在左侧列表中选择或新建能力。"))
                }
            }
        }
        .navigationSplitViewStyle(.balanced)
        .alert("导入", isPresented: Binding(
            get: { importAlertMessage != nil },
            set: { if !$0 { importAlertMessage = nil } }
        )) {
            Button("好", role: .cancel) { importAlertMessage = nil }
        } message: {
            Text(importAlertMessage ?? "")
        }
        .onChange(of: importPayload) { _, payload in
            guard let payload else { return }
            importAbility(from: payload)
            importPayload = nil
        }
        .onAppear {
            if selectedAbilityID == nil {
                selectedAbilityID = abilities.first?.id
            }
        }
        .onChange(of: abilities.count) { _, _ in
            if let sid = selectedAbilityID, abilities.contains(where: { $0.id == sid }) == false {
                selectedAbilityID = abilities.first?.id
            }
        }
        .sheet(isPresented: $showingAddAbility) {
            NavigationStack {
                Form {
                    TextField("名称", text: $newAbilityName)
                        .font(GengyunAppearance.pingFang(17, weight: .regular))
                }
                .navigationTitle("新能力")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("取消") { showingAddAbility = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("创建") {
                            createAbility()
                            showingAddAbility = false
                        }
                        .disabled(newAbilityName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }

    private func abilityRow(_ ability: Ability) -> some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 4) {
                Text(ability.name.isEmpty ? "未命名" : ability.name)
                    .font(GengyunAppearance.pingFang(17, weight: .medium))
                if !ability.tags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(ability.tags.prefix(3), id: \.id) { tag in
                            Circle()
                                .fill(Color(hex: tag.colorHex))
                                .frame(width: 6, height: 6)
                        }
                        if ability.tags.count > 3 {
                            Text("…")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            Spacer()
            Text("\(ability.componentSum)")
                .font(GengyunAppearance.pingFang(15, weight: .semibold))
                .foregroundStyle(.secondary)
        }
    }

    private func createAbility() {
        let name = newAbilityName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        let next = (abilities.map(\.sortIndex).max() ?? -1) + 1
        let ability = Ability(name: name, sortIndex: next)
        modelContext.insert(ability)
        selectedAbilityID = ability.id
    }

    private func deleteAbilities(at offsets: IndexSet) {
        let victims = offsets.compactMap { idx -> Ability? in
            guard abilities.indices.contains(idx) else { return nil }
            return abilities[idx]
        }
        for ability in victims {
            if selectedAbilityID == ability.id {
                selectedAbilityID = nil
            }
            modelContext.delete(ability)
        }
    }

    private func importFromPasteboard() {
        if let s = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines), !s.isEmpty {
            if let data = s.data(using: .utf8), let p = try? AbilitySharePayload.decode(from: data) {
                importAbility(from: p)
                return
            }
            if let url = URL(string: s), let p = try? AbilitySharePayload.parse(url: url) {
                importAbility(from: p)
                return
            }
        }
        importAlertMessage = "剪贴板中没有可用的能力数据。"
    }

    private func importAbility(from payload: AbilitySharePayload) {
        guard payload.v == 1 else {
            importAlertMessage = "无法导入：不支持的分享版本。"
            return
        }
        let next = (abilities.map(\.sortIndex).max() ?? -1) + 1
        let ability = Ability(name: payload.name, sortIndex: next)
        modelContext.insert(ability)
        for t in payload.tags {
            let tag = AbilityTag(title: t.title, colorHex: t.colorHex, ability: ability)
            ability.tags.append(tag)
        }
        for (i, c) in payload.components.enumerated() {
            let comp = AbilityComponent(title: c.title, value: 0, sortIndex: i, ability: ability)
            ability.components.append(comp)
        }
        selectedAbilityID = ability.id
        importAlertMessage = "已导入「\(payload.name)」，细分数值已置为 0。"
    }
}
