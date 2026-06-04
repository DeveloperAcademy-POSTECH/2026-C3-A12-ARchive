//
//  ARSpace.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/1/26.
//

import Foundation
import SwiftData
import SwiftUI

struct ARSpace :Identifiable{
    let id: UUID
    let spaceName: String
    let worldData: Data
}

@Model
class ARSpaceModel {
    var id: UUID = UUID()
    var spaceName: String = ""
    @Attribute(.externalStorage) var worldData: Data?
    
    init(spaceName: String, worldData: Data? = nil) {
        self.spaceName = spaceName
        self.worldData = worldData
    }
}
