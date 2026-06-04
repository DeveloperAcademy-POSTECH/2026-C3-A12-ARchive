//
//  PostItCreateViewModel.swift
//  ARchive
//
//  Created by JENNA on 6/2/26.
//

import Foundation
import SwiftUI
internal import Combine

class PostItCreateViewModel: ObservableObject {
    @Published var contentText: String = ""
    @Published var selectedColor: PostItColor = .yellow
    @Published var isConfirmed: Bool = false
    
    var isButtonDisabled: Bool {
        contentText.isEmpty
    }
    
    var currentPostItModel: PostItModel {
        PostItModel(
                text: contentText,
                authorName: "제나",
                dateString: "26.06.02(화)",
                colorName: selectedColor.rawValue
            )
        }
    
    func savePostIt(locationData: Data, authorID: String, spaceID: UUID) {
        isConfirmed = true
        
        let finalUiModel = currentPostItModel
        
        // CloudKit 전송용
        let cloudKitRecord = ARRecord (
            id: UUID(),
            nickName: finalUiModel.authorName,
            content: .postIt(text: finalUiModel.text, colorHex: finalUiModel.colorName),
            locationData: locationData,
            createdAt: Date(),
            updatedAt: Date(),
            authorID: authorID,
            spaceID: spaceID
        )
        
        print("뷰 모델에서 포스트잇 CloudKit용 데이터 생성 완료: \(cloudKitRecord)")
        
        // TODO: 나중에 업로드 함수 연결
        // uploadToCloudKit(record: cloudKitRecord)
    }
    
    
}
