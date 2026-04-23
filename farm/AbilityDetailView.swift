//
//  AbilityDetailView.swift
//  farm
//

import SwiftUI
import SwiftData

struct AbilityDetailView: View {
    @Bindable var ability: Ability

    @State private var showingTagSheet = false
    @State private var newTagTitle = ""
    @State private var newTagColor = Color(red: 0, green: 0.48, blue: 1)

    private var sortedComponents: [AbilityComponent] {
        ability.components.sorted { $0.sortIndex < $1.sortIndex }
    }

    var body: some View {
        List {
            Section("名称") {
                TextField("能力名称", text: $ability.name)
                    .font(GengyunAppearance.pingFang(17, weight: .regular))
            }

            Section {
                if ability.tags.isEmpty {
                    Text("暂无标签")
                        .foregroundStyle(.secondary)
                        .font(GengyunAppearance.pingFang(15, weight: .regular))
                } else {
                    ForEach(ability.tags.sorted { $0.title < $1.title }, id: \.id) { tag in
                        HStack(spacing: 10) {
                            Circle()
                                .fill(Color(hex: tag.colorHex))
                                .frame(width: 10, height: 10)
                            Text(tag.title)
                                .font(GengyunAppearance.pingFang(16, weight: .medium))
                        }
                    }
                    .onDelete(perform: deleteTags)
                }
                Button {
                    newTagTitle = ""
                    newTagColor = GengyunAppearance.accentBlue
                    showingTagSheet = true
                } label: {
                    Label("添加标签", systemImage: "tag")
                }
            } header: {
                Text("标签")
            }

            Section {
                if sortedComponents.isEmpty {
                    Text("暂无细分项，能力经验为各细分数值之和。")
                        .foregroundStyle(.secondary)
                        .font(GengyunAppearance.pingFang(15, weight: .regular))
                } else {
                    ForEach(sortedComponents, id: \.id) { comp in
                        @Bindable var c = comp
                        VStack(alignment: .leading, spacing: 8) {
                            TextField("细分名称", text: $c.title)
                                .font(GengyunAppearance.pingFang(16, weight: .regular))
                            Stepper(value: $c.value, in: 0...10_000_000, step: 1) {
                                Text("数值 \(c.value)")
                                    .font(GengyunAppearance.pingFang(15, weight: .medium))
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .onDelete(perform: deleteComponents)
                }
                Button {
                    addComponent()
                } label: {
                    Label("添加细分", systemImage: "plus.circle")
                }
            } header: {
                Text("细分")
            } footer: {
                Text("小计：\(ability.componentSum)（计入总经验）")
                    .font(GengyunAppearance.pingFang(13, weight: .regular))
            }

            Section("分享") {
                if let url = try? AbilitySharePayload.export(from: ability).shareURL() {
                    ShareLink(item: url, subject: Text(ability.name), message: Text("用「耕耘」打开链接即可导入能力结构（数值为 0）。")) {
                        Label("分享导入链接", systemImage: "square.and.arrow.up")
                    }
                }
                if let data = try? AbilitySharePayload.export(from: ability).jsonData(),
                   let json = String(data: data, encoding: .utf8)
                {
                    ShareLink(item: json, subject: Text(ability.name)) {
                        Label("分享 JSON 文本", systemImage: "doc.text")
                    }
                }
            }
        }
        .navigationTitle(ability.name.isEmpty ? "未命名能力" : ability.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingTagSheet) {
            NavigationStack {
                Form {
                    TextField("标签文字", text: $newTagTitle)
                    ColorPicker("颜色", selection: $newTagColor, supportsOpacity: false)
                }
                .navigationTitle("新标签")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("取消") { showingTagSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("添加") { addTag() }
                            .disabled(newTagTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }

    private func addTag() {
        let title = newTagTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        let hex = newTagColor.toHexRGB()
        let tag = AbilityTag(title: title, colorHex: hex, ability: ability)
        ability.tags.append(tag)
        showingTagSheet = false
    }

    private func addComponent() {
        let next = (ability.components.map(\.sortIndex).max() ?? -1) + 1
        let comp = AbilityComponent(title: "新细分", value: 0, sortIndex: next, ability: ability)
        ability.components.append(comp)
    }

    private func deleteTags(at offsets: IndexSet) {
        let sorted = ability.tags.sorted { $0.title < $1.title }
        for i in offsets {
            let id = sorted[i].id
            ability.tags.removeAll { $0.id == id }
        }
    }

    private func deleteComponents(at offsets: IndexSet) {
        let snapshot = ability.components.sorted { $0.sortIndex < $1.sortIndex }
        let ids = offsets.compactMap { i -> UUID? in
            guard snapshot.indices.contains(i) else { return nil }
            return snapshot[i].id
        }
        for id in ids {
            ability.components.removeAll { $0.id == id }
        }
    }
}
