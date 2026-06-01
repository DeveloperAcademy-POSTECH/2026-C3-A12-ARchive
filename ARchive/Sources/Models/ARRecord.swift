//
//  ARRecord.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/1/26.
//

import Foundation

enum ARContentType: Codable{
    case postIt(text: String,colorHex: String)
    case polaroid(text: String, imageData: Data)
}

struct ARRecord: Identifiable{
    let id: UUID
    let nickName: String
    var content:ARContentType //postIt or polaroid 적으면 됨
    let locationData: Data
    let createdAt: Date
    var updatedAt: Date
    let authorID: String //UserProfile과의 연결 (Cloudkit용)
    let spaceID: UUID //ARSpace와의 연결 (Cloudkit용)
}
