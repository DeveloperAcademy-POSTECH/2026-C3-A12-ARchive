//
//  ItemGroup.swift
//  ARchive
//
//  Created by 카린 on 6/10/26.
//

import RealityKit
import Foundation

final class ItemGroup {
    let members: [PlacedItem]
    let anchor: AnchorEntity

    init(members: [PlacedItem], anchor: AnchorEntity) {
        self.members = members
        self.anchor = anchor
    }
}
