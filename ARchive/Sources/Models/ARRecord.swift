//
//  ARRecord.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/1/26.
//

import Foundation

struct ARRecord: Identifiable{
    let id: UUID
    let contentType: RecordContentType //postIt of polaroid 적으면 됨
    let nickName: String
    let text: String
    let imageData: Data? //폴라로이드는 없어도 되는 값이라서 옵셔널
    let locationData: Data
    let createdAt: Date
    let updatedAt: Date
    let colorHex: String? //폴라로이드는 없어도 되는 값이라서 옵셔널
    let authorID: String //UserProfile과의 연결 (Cloudkit용)
    let spaceID: UUID //ARSpace와의 연결 (Cloudkit용)
}
