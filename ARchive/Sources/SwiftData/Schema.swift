//
//  SwiftUIView.swift
//  ARchive
//
//  Created by Karin on 6/3/26.
//

import Foundation
import SwiftData
import SwiftUI

@Model
class ARRecordModel {
    var id: UUID = UUID() // CloudKit은 unique 제약을 지원하지 않음 -> @Attribute(.unique) 사용 불가
    var nickName: String = "" // CloudKit은 모든 프로퍼티가 기본값을 갖거나 옵셔널이어야 함
    var content: ARContentType? //postIt or polaroid
    var locationData: Data = Data()
    var createdAt: Date = Date() // 입력하는 그 순간의 현재 시각
    var updatedAt: Date = Date()
    var authorID: String = "" //UserProfile과의 연결 (Cloudkit용)
    var spaceID: UUID = UUID() //ARSpace와의 연결 (Cloudkit용)
    //var imageData: Data = Data() // ARContentType의 imageData가 포함되어있기 때문에 여기서도 포함시키는 게 맞는지 확인 필요
    
    init (
        nickName: String,
        content: ARContentType? = nil,// ARContentType이 enum이므로 Codable로 변경해야 하는지 확인 필요
        locationData: Data,
        authorID: String,
        spaceID: UUID,
        imageData: Data
    ) {
        self.nickName = nickName
        self.content = content
        self.locationData = locationData
        self.authorID = authorID
        self.spaceID = spaceID
        //self.imageData = imageData
    }
}
