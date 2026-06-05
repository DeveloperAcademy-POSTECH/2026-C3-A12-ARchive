//
//  ARSceneViewModel.swift
//  ARchive
//
//  Created by 김나영 on 6/3/26.
//

import Foundation
import SwiftUI
import ARKit
import SwiftData

@Observable
class ARSceneViewModel {
    var showMesh: Bool = false
    var showConfirmAlert: Bool = false
    var pendingTransform: simd_float4x4? = nil
    var pendingContent: ARContentType? = nil
    var isMenuExpanded: Bool = false
    
    var selectedDestination: CreateMode? = nil
    var isPostItReadyForPlacement: Bool = false {
        didSet {
            showMesh = isPostItReadyForPlacement
        }
    }
    var isPolaroidReadyForPlacement: Bool = false {
        didSet {
            showMesh = isPolaroidReadyForPlacement
        }
    }
    var showPhotoAlert: Bool = false
    var selectedImage:UIImage = UIImage()
    
    var pendingPostItModel: PostItModel? = nil
    var pendingPolaroidModel: PolaroidModel? = nil
    
    //temporary
    var nickName: String = "euno"
    var authorID: String = "user-123"
    var spaceID: UUID = UUID()
    var modelContext: ModelContext?
    
    // 드래그가 끝났을 때의 로직 처리
    func handleDragEnded(at location: CGPoint) -> Bool {
        if let transform = ARManager.shared.getTransform(at: location) {
            pendingTransform = transform
            ARManager.shared.pauseSession()
            showConfirmAlert = true
//            isPostItReadyForPlacement = false
            return true
        } else {
            print("실패: 평면을 찾지 못함")
            return false
        }
    }
    
    // 알림창에서 '확인'을 눌렀을 때의 로직
    func confirmPlacement() {
        if let transform = pendingTransform {
            // 포스트잇인지 폴라로이드인지 판단해서 각각 함수 호출
            if let postItData = pendingPostItModel {
                let anchorID = ARManager.shared.placePostIt(at: transform, model: postItData)
                if let anchorID {
                    if let modelContext {
                        let record = ARRecordModel(
                            nickName: nickName,
                            content: .postIt(text: postItData.text,colorHex: postItData.colorName),
                            anchorID: anchorID,
                            authorID: authorID,
                            spaceID: spaceID
                        )
                        DataManager.shared.saveARRecord(record, context: modelContext)
                    }
                }
            } else if let polaroidData = pendingPolaroidModel {
                ARManager.shared.placePolaroid(at: transform, model: polaroidData)
            }
        }
        pendingTransform = nil
        isPostItReadyForPlacement = false
        isPolaroidReadyForPlacement = false
        ARManager.shared.resumeSession()
        pendingPostItModel = nil
        pendingPolaroidModel = nil

    }
    
    // 알림창에서 '취소'를 눌렀을 때의 로직
    func cancelPlacement() {
        pendingTransform = nil
        ARManager.shared.resumeSession()
    }
    
    // Mesh 토글 로직
    func toggleMesh() {
        withAnimation {
            showMesh.toggle()
        }
    }
    
    func toggleMenu() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            isMenuExpanded.toggle()
        }
    }
}
