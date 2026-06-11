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
import RealityKit

@Observable
class ARSceneViewModel {
    var showMesh: Bool = false
    var showConfirmAlert: Bool = false
    var pendingTransform: simd_float4x4? = nil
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
    
    var restoredPostItRecords: [ARRecordModel] = []
    var isARSpaceReady: Bool = false
    
    //temporary
    var nickName: String = "euno"
    var authorID: String = "user-123"
    var spaceID: UUID = UUID()
    var modelContext: ModelContext?
    
    // TODO: - ARWorldMap 저장을 위한 현재 ARSpaceModel 보관
    var currentSpace: ARSpaceModel?
    
    // 충돌 알림용
    var showOverlapAlert: Bool = false
    
    let currentNickname = "euno"
    let currentAuthorID = "user-123"
    
    // 드래그가 끝났을 때의 로직 처리
    func handleDragEnded(at location: CGPoint) -> Bool {
        // 손을 뗀 자리에 이미 다른 물체가 놓여있다면?
        if ARManager.shared.isSpaceOccupied(at: location) {
            print("실패: 겹침 문제 발생")
            
            // 에러용 진동
            let failureGenerator = UINotificationFeedbackGenerator()
            failureGenerator.notificationOccurred(.error)
            
            showOverlapAlert = true
            
            return false
        }
        
        // 자리가 비었다면 원래대로
        if let transform = ARManager.shared.getTransform(at: location) {
            pendingTransform = transform
            ARManager.shared.pauseSession()
            showConfirmAlert = true
            return true
        } else {
            print("실패: 평면을 찾지 못함")
            return false
        }
    }
    
    // 알림창에서 '확인'을 눌렀을 때의 로직
    //동기 함수.
    func confirmPlacement() {
        var didResumeSessionForWorldMap = false
        
        if let transform = pendingTransform {
            // 포스트잇인지 폴라로이드인지 판단해서 각각 함수 호출
            if let postItData = pendingPostItModel {
                let anchorID = ARManager.shared.placePostIt(at: transform, model: postItData)
                if let anchorID {
                    
                    ARManager.shared.registerPlacedItem(anchorID: anchorID, transform: transform)  // ← 카린 추가
                    
                    if let modelContext {
                        // PostIt 배치 저장 확인용 로그
                        print("[PostIt] 배치 확정 anchorID: \(anchorID), spaceID: \(spaceID), text: \(postItData.text)")
                        
                        // SwiftData 저장용 ARRecordModel 생성
                        let record = ARRecordModel(
                            nickName: nickName,
                            content: .postIt(text: postItData.text,colorHex: postItData.colorName),
                            anchorID: anchorID,
                            authorID: authorID,
                            spaceID: spaceID,
                            // ARWorldMap relocalization이 늦거나 실패해도 PostIt을 다시 보여주기 위한 transform 저장
                            transformData: DataManager.shared.encodeTransform(transform)
                        )
                        DataManager.shared.saveARRecord(record, context: modelContext)
                        
                        // PostIt 배치 성공 후 현재 ARWorldMap을 ARSpaceModel.worldData로 저장
                        if let session = ARManager.shared.arView?.session,
                           let currentSpace {
                            // pause 상태에서 추가한 ARAnchor가 맵에 반영되도록 session을 먼저 재개
                            ARManager.shared.resumeSession()
                            didResumeSessionForWorldMap = true
                            
                            Task.detached(priority: .background) {
                                                    // 백그라운드에서 안전하게 맵 데이터 직렬화 및 파일 저장 수행
                                                    print("[ARWorldMap] 백그라운드 저장 시작")
                                                    DataManager.shared.saveCurrentWorldMap(from: session, to: currentSpace, context: modelContext)
                                                    print("[ARWorldMap] 백그라운드 저장 완료")
                                                }
                        }
                    }
                }
                //polaroid
            } else if let polaroidData = pendingPolaroidModel {
//                ARManager.shared.placePolaroid(at: transform, model: polaroidData) // TODO: 아래 placePolaroid 호출과 중복 배치되어 필요 없어서 주석처리
                let anchorID = ARManager.shared.placePolaroid(at: transform, model: polaroidData)
                if let anchorID {
                    
                    ARManager.shared.registerPlacedItem(anchorID: anchorID, transform: transform)  // ← 카린 추가
                    
                    if let modelContext {
                        // Polaroid 배치 저장 확인용 로그
                        print("[Polaroid] 배치 확정 anchorID: \(anchorID), spaceID: \(spaceID), text: \(polaroidData.text)")
                        
                        // SwiftData 저장을 위해 Polaroid UIImage를 Data로 변환
                        if let imageData = polaroidData.image?.jpegData(compressionQuality: 0.8) {
                            // SwiftData 저장용 ARRecordModel 생성
                            let record = ARRecordModel(
                                nickName: nickName,
                                content: .polaroid(text: polaroidData.text, imageData: imageData),
                                anchorID: anchorID,
                                authorID: authorID,
                                spaceID: spaceID,
                                // ARWorldMap relocalization이 늦거나 실패해도 Polaroid를 다시 보여주기 위한 transform 저장
                                transformData: DataManager.shared.encodeTransform(transform)
                            )
                            DataManager.shared.saveARRecord(record, context: modelContext)
                            
                            // Polaroid 배치 성공 후 현재 ARWorldMap을 ARSpaceModel.worldData로 저장
                            if let session = ARManager.shared.arView?.session,
                               let currentSpace {
                                // pause 상태에서 추가한 ARAnchor가 맵에 반영되도록 session을 먼저 재개
                                ARManager.shared.resumeSession()
                                didResumeSessionForWorldMap = true
                                
                                Task { @MainActor in
                                    // ARAnchor가 ARSession에 반영될 시간을 짧게 준 뒤 ARWorldMap을 비동기로 저장
                                    try? await Task.sleep(nanoseconds: 500_000_000)
                                    print("[ARWorldMap] 저장 요청 시작 spaceID: \(currentSpace.id)")
                                    DataManager.shared.saveCurrentWorldMap(from: session, to: currentSpace, context: modelContext)
                                }
                            }
                        } else {
                            print("[Polaroid] 저장 실패: imageData 변환 실패")
                        }
                    }
                }
            }
        }
        pendingTransform = nil
        isPostItReadyForPlacement = false
        isPolaroidReadyForPlacement = false
        if !didResumeSessionForWorldMap {
            ARManager.shared.resumeSession()
        }
        pendingPostItModel = nil
        pendingPolaroidModel = nil
    }
    
    // 배치 시 뒤로가기 버튼
    func discardPlacement() {
        isPostItReadyForPlacement = false
        isPolaroidReadyForPlacement = false
        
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
    
    // TODO: - SwiftData 저장을 위한 modelContext 및 기본 ARSpaceModel 주입
    func setupCurrentSpace() {
        guard let context = modelContext else {
            print("[에러] ModelContext가 주입되지 않아 공간을 설정할 수 없습니다.")
            return
        }
        
        let space: ARSpaceModel
        
        if let savedSpace = DataManager.shared.fetchDefaultARSpace(context: context) {
            space = savedSpace
        } else {
            // 앱 재실행 복원을 위해 매번 UUID를 새로 쓰지 않고 기본 ARSpaceModel을 저장해서 재사용
            let newSpace = ARSpaceModel(spaceName: "기본 공간")
            DataManager.shared.saveARSpace(newSpace, context: context)
            space = newSpace
        }
        
        currentSpace = space
        restoredPostItRecords = DataManager.shared.fetchARRecords(spaceID: space.id, context: context)
        // AR 공간 준비 및 복원 대상 기록 확인용 로그
        print("[ARScene] 공간 준비 완료 spaceID: \(space.id), restoredPostItCount: \(restoredPostItRecords.count)")
        
        nickName = currentNickname
        authorID = currentAuthorID
        spaceID = space.id
//        modelContext = modelContext
        currentSpace = space
        // 기본 공간과 저장 기록이 준비된 뒤 ARViewContainer를 생성해서 앱 진입 시 세션 2회 실행 방지
        isARSpaceReady = true
    }
    
    // TODO: - 테스트용 ARWorldMap 초기화 버튼 액션
    func resetCurrentWorldMapForTest() {
        guard let currentSpace else {
            print("[ARWorldMap] 초기화 실패: currentSpace 없음")
            return
        }
        
        guard let context = modelContext else {
            print("[ARWorldMap] 초기화 실패: ModelContext 없음")
            return
        }
        
        // 저장된 ARWorldMap을 비워 다른 장소에서도 새롭게 스캔할 수 있게 준비
        DataManager.shared.clearWorldMap(for: currentSpace, context: context)
        currentSpace.worldData = nil
        
        // 기존 저장 기록 fallback 복원이 새 테스트 공간에 뜨지 않도록 화면 복원 목록만 비움
        restoredPostItRecords = []
        
        // 현재 AR 화면과 tracking을 초기화해서 새 장소 테스트 시작
        ARManager.shared.resetSessionForNewSpaceTest()
    }
}
