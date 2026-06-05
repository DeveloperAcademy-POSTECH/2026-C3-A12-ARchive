//
//  PolaroidCreateViewModel.swift
//  ARchive
//
//  Created by JENNA on 6/2/26.
//

import SwiftUI
import CloudKit
internal import Combine

class PolaroidCreateViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var polaroidImage: UIImage = UIImage()
    @Published var showGallery: Bool = false
    @Published var showInternalAlert = false
    
    // 카메라 관련
    @State private var showCamera: Bool = false
    @State private var capturedImage: UIImage = UIImage()
    
    let maxCharacterLimit: Int = 15
    
    var isButtonDisabled: Bool {
        polaroidImage == UIImage()
    }
    
    var currentPolaroidModel: PolaroidModel {
        PolaroidModel(
            text: inputText,
            authorName: "제나", // TODO: 실제 로그인 유저 연동
            dateString: "26.05.30(토)", // TODO: 시스템 날짜 연동
            image: polaroidImage == UIImage() ? nil : polaroidImage
        )
    }
    
    func savePolaroidToCloudKit(anchorID: UUID, authorID: String, spaceID: UUID) {
            // 이미지를 0과 1의 바이너리 Data 포맷으로 압축 변환
            guard let imageData = polaroidImage.jpegData(compressionQuality: 0.8) else { return }
            
            let finalUiModel = currentPolaroidModel
            
            let cloudKitRecord = ARRecord(
                id: UUID(),
                nickName: finalUiModel.authorName,
                content: .polaroid(text: finalUiModel.text, imageData: imageData),
                anchorID: anchorID,
                createdAt: Date(),
                updatedAt: Date(),
                authorID: authorID,
                spaceID: spaceID
            )
            
            print(" 뷰 모델에서 폴라로이드 CloudKit용 데이터 생성 완료: \(cloudKitRecord)")
        
            // TODO: 나중에 업로드 함수 연결
            // uploadToCloudKit(record: cloudKitRecord)
        }
    
}
