//
//  Item.swift
//  farm
//
//  Created by 嚻 Hinaw on 2026/4/12.
//

import Foundation
import SwiftData

@Model
final class Item {
    var timestamp: Date
    
    init(timestamp: Date) {
        self.timestamp = timestamp
    }
}
