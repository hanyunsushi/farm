//
//  AbilitySharePayload.swift
//  farm
//

import Foundation

/// 分享/导入用的纯 JSON 结构（导入时数值清零）。
struct AbilitySharePayload: Codable, Equatable {
    static let scheme = "farm"
    static let host = "import"

    var v: Int
    var name: String
    var tags: [TagDTO]
    var components: [ComponentDTO]

    struct TagDTO: Codable, Equatable {
        var title: String
        var colorHex: String
    }

    struct ComponentDTO: Codable, Equatable {
        var title: String
    }

    static func export(from ability: Ability) -> AbilitySharePayload {
        let sortedTags = ability.tags.sorted { $0.title < $1.title }
        let sortedComponents = ability.components.sorted { $0.sortIndex < $1.sortIndex }
        return AbilitySharePayload(
            v: 1,
            name: ability.name,
            tags: sortedTags.map { TagDTO(title: $0.title, colorHex: $0.colorHex) },
            components: sortedComponents.map { ComponentDTO(title: $0.title) }
        )
    }

    func jsonData() throws -> Data {
        let enc = JSONEncoder()
        enc.outputFormatting = [.sortedKeys]
        return try enc.encode(self)
    }

    static func decode(from data: Data) throws -> AbilitySharePayload {
        try JSONDecoder().decode(AbilitySharePayload.self, from: data)
    }

    /// `farm://import?<base64url>`
    func shareURL() throws -> URL {
        let data = try jsonData()
        let b64 = data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
        var c = URLComponents()
        c.scheme = Self.scheme
        c.host = Self.host
        c.queryItems = [URLQueryItem(name: "d", value: b64)]
        guard let url = c.url else {
            throw NSError(domain: "AbilitySharePayload", code: 1)
        }
        return url
    }

    static func parse(url: URL) throws -> AbilitySharePayload {
        guard url.scheme?.lowercased() == scheme,
              url.host?.lowercased() == host
        else {
            throw NSError(domain: "AbilitySharePayload", code: 2)
        }
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
        guard let b64 = items?.first(where: { $0.name == "d" })?.value else {
            throw NSError(domain: "AbilitySharePayload", code: 3)
        }
        var padded = b64
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
        while padded.count % 4 != 0 { padded.append("=") }
        guard let data = Data(base64Encoded: padded) else {
            throw NSError(domain: "AbilitySharePayload", code: 4)
        }
        return try decode(from: data)
    }
}
