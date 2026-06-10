//
//  Userprofile.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/1/26.
//

import Foundation
import SwiftUI
import SwiftData

struct Userprofile :Identifiable{
    let id : UUID
    let nickName: String
}

@Model
class UserProfileModel : Identifiable {
    var id: UUID = UUID()
    var nickName: String = ""
    
    init(nickName: String) {
        self.nickName = nickName
    }
}
