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
    // TODO: - ARWorldMap 저장 재시도를 ViewModel에서 관리하기 위한 기본 횟수
    private let worldMapSaveRetryCount: Int = 10
    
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
                            spaceID: spaceID
//                            // TODO: - anchor 기반 복원을 우선하기 때문에 transform fallback 저장은 현재 사용하지 않아 주석처리
//                            transformData: DataManager.shared.encodeTransform(transform)
                        )
                        DataManager.shared.saveARRecord(record, context: modelContext)
                        
                        // PostIt 배치 성공 후 현재 ARWorldMap을 ARSpaceModel.worldData로 저장
                        if let session = ARManager.shared.arView?.session,
                           let currentSpace {
                            // pause 상태에서 추가한 ARAnchor가 맵에 반영되도록 session을 먼저 재개
                            ARManager.shared.resumeSession()
                            didResumeSessionForWorldMap = true
                            
                            // TODO: - ARWorldMap 저장 재시도는 ViewModel에서 관리
                            scheduleWorldMapSave(from: session, to: currentSpace, context: modelContext)
                        }
                    }
                }
                //polaroid
            } else if let polaroidData = pendingPolaroidModel {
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
                                spaceID: spaceID
//                                // TODO: - anchor 기반 복원을 우선하기 때문에 transform fallback 저장은 현재 사용하지 않아 주석처리
//                                transformData: DataManager.shared.encodeTransform(transform)
                            )
                            DataManager.shared.saveARRecord(record, context: modelContext)
                            
                            // Polaroid 배치 성공 후 현재 ARWorldMap을 ARSpaceModel.worldData로 저장
                            if let session = ARManager.shared.arView?.session,
                               let currentSpace {
                                // pause 상태에서 추가한 ARAnchor가 맵에 반영되도록 session을 먼저 재개
                                ARManager.shared.resumeSession()
                                didResumeSessionForWorldMap = true
                                
                                // TODO: - ARWorldMap 저장 재시도
                                scheduleWorldMapSave(from: session, to: currentSpace, context: modelContext)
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
    
    // TODO: - ARWorldMap 저장 첫 요청을 지연 실행
    private func scheduleWorldMapSave(from session: ARSession, to space: ARSpaceModel, context: ModelContext) {
        // ARAnchor가 ARSession과 ARWorldMap에 반영될 시간을 확보하기 위해 저장 요청을 조금 늦춤
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: false) { [weak self] _ in
            self?.saveWorldMapWithRetry(from: session, to: space, context: context, retryCount: self?.worldMapSaveRetryCount ?? 0)
        }
    }
    
    // TODO: - ARWorldMap 저장 실패 시 ViewModel에서 재시도 관리
    private func saveWorldMapWithRetry(from session: ARSession, to space: ARSpaceModel, context: ModelContext, retryCount: Int) {
        print("[ARWorldMap] 저장 요청 시작 spaceID: \(space.id), retryCount: \(retryCount)")
        
        DataManager.shared.saveCurrentWorldMap(from: session, to: space, context: context) { [weak self] isSuccess in
            guard !isSuccess else { return }
            
            guard retryCount > 0 else {
                print("[ARWorldMap] 저장 최종 실패: 공간 특징점 부족 또는 worldMap 생성 실패")
                return
            }
            
            // Multipeer delegate 흐름과 충돌을 줄이기 위해 Task.sleep 대신 Timer 재시도 사용
            Timer.scheduledTimer(withTimeInterval: 2.0, repeats: false) { _ in
                self?.saveWorldMapWithRetry(from: session, to: space, context: context, retryCount: retryCount - 1)
            }
        }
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
    
    // TODO: - SwiftData 저장을 위한 modelContext 및 UUID 기반 ARSpaceModel 주입
    func setupCurrentSpace() {
        guard let context = modelContext else {
            print("[에러] setupCurrenctSpace 에러")
            return
        }
        
        let space: ARSpaceModel
        
        // TODO: - 앱 재실행 후 마지막으로 사용한 ARSpaceModel을 우선 복원
        if let lastSpaceID = DataManager.shared.fetchLastActiveSpaceID(),
           let savedSpace = DataManager.shared.fetchARSpace(id: lastSpaceID, context: context) {
            space = savedSpace
        } else {
            // TODO: - 마지막 사용 공간이 없으면 새 UUID 기반 ARSpaceModel 생성
            let newSpaceID = UUID()
            let newSpace = ARSpaceModel(spaceName: newSpaceID.uuidString)
            newSpace.id = newSpaceID
            DataManager.shared.saveARSpace(newSpace, context: context)
            // TODO: - 새 UUID 공간을 마지막 사용 공간으로 저장
            DataManager.shared.saveLastActiveSpaceID(newSpace.id)
            space = newSpace
        }
        
        currentSpace = space
        restoredPostItRecords = DataManager.shared.fetchARRecords(spaceID: space.id, context: context)
        // AR 공간 준비 및 복원 대상 기록 확인용 로그
        print("[ARScene] 공간 준비 완료 spaceID: \(space.id), restoredPostItCount: \(restoredPostItRecords.count)")
        
        nickName = currentNickname
        authorID = currentAuthorID
        spaceID = space.id
        // TODO: - 현재 선택된 공간을 마지막 사용 공간으로 저장
        DataManager.shared.saveLastActiveSpaceID(space.id)
        currentSpace = space
        // 기본 공간과 저장 기록이 준비된 뒤 ARViewContainer를 생성해서 앱 진입 시 세션 2회 실행 방지
        isARSpaceReady = true
    }
    
    // TODO: - 테스트용 ARWorldMap 초기화 버튼 액션
    func resetCurrentWorldMapForTest() {
        guard let modelContext else{
            return
        }
        //새 장소를 위한 UUID 생성
        let spaceUUID = UUID()
        let spaceName = String(describing: spaceUUID)
        //새 장소 테스트를 위한 새 ARSpaceModel 생성
        let newSpace = ARSpaceModel(spaceName: spaceName)
        DataManager.shared.saveARSpace(newSpace, context: modelContext)
        // TODO: - 새 장소 버튼으로 생성한 공간을 앱 재실행 시 다시 쓰도록 저장
        DataManager.shared.saveLastActiveSpaceID(newSpace.id)
        //현재 ARSceneView가 바라보는 공간을 새 공간으로 교체
        currentSpace = newSpace
        spaceID = newSpace.id
        //새 장소에서는 기존 기록을 복원하지 않도록 복원 대상 비우기
        restoredPostItRecords = []
        //현재 AR화면과 tracking을 초기화해서 새 장소 테스트 시작.
        ARManager.shared.resetSessionForNewSpaceTest()
        print("새장소 테스트 시작 spaceID: \(newSpace.id)")
        
    }
}
