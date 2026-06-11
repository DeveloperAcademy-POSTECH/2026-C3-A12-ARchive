//
//  ARViewContainer.swift
//  ARchive
//
//  Created by 김나영 on 5/31/26.
//

import SwiftUI
import RealityKit
import ARKit
import UIKit

// TODO: RealityKit과 ARKit을 연결하는 틀 (LiDAR 전용)
struct ARViewContainer: UIViewRepresentable {
    let isMeshVisible: Bool
    let worldMapData: Data?
    // TODO: - PostIt과 Polaroid를 함께 복원하기 위한 ARRecordModel 목록
    let postItRecords: [ARRecordModel]
    
    init(isMeshVisible: Bool, worldMapData: Data? = nil, postItRecords: [ARRecordModel] = []) {
        self.isMeshVisible = isMeshVisible
        self.worldMapData = worldMapData
        self.postItRecords = postItRecords
    }
    
    class Coordinator: NSObject, ARCoachingOverlayViewDelegate, ARSessionDelegate {
        var appliedWorldMapDataSize: Int?
        // TODO: - 기존 이름은 유지하되 PostIt/Polaroid 공통 복원 기록으로 사용
        var postItRecords: [ARRecordModel] = []
        var restoredAnchorIDs: Set<UUID> = []
        var restoredRecordIDs: Set<UUID> = []
        var didScheduleFallbackRestore: Bool = false
        
        func coachingOverlayViewDidDeactivate(_ coachingOverlayView: ARCoachingOverlayView) {
            print("공간 인식 완료 -> 코칭 뷰 종료")
        }
        
        func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
            for anchor in anchors {
                guard !restoredAnchorIDs.contains(anchor.identifier),
                      let record = postItRecords.first(where: { $0.anchorID == anchor.identifier }),
                      !restoredRecordIDs.contains(record.id) else { continue }
                
                restoredAnchorIDs.insert(anchor.identifier)
                restoredRecordIDs.insert(record.id)
                
                Task { @MainActor in
                    if let postItModel = makePostItModel(from: record) {
                        // 저장된 anchorID와 복원된 ARAnchor.identifier가 일치할 때 PostIt Entity 재생성
                        print("[PostIt Restore] ARAnchor 매칭 복원 anchorID: \(anchor.identifier), recordID: \(record.id)")
                        ARManager.shared.restorePostIt(on: anchor, model: postItModel)
                    } else if let polaroidModel = makePolaroidModel(from: record) {
                        // 저장된 anchorID와 복원된 ARAnchor.identifier가 일치할 때 Polaroid Entity 재생성
                        print("[Polaroid Restore] ARAnchor 매칭 복원 anchorID: \(anchor.identifier), recordID: \(record.id)")
                        ARManager.shared.restorePolaroid(on: anchor, model: polaroidModel)
                    }
                }
            }
        }
        
        // TODO: - SwiftData ARRecordModel을 기존 PostItModel 흐름으로 변환
        private func makePostItModel(from record: ARRecordModel) -> PostItModel? {
            guard let content = record.content else { return nil }
            
            switch content {
            case .postIt(let text, let colorHex):
                return PostItModel(
                    text: text,
                    authorName: record.nickName,
                    dateString: record.createdAt.formatted(date: .abbreviated, time: .omitted),
                    colorName: colorHex
                )
            case .polaroid:
                // TODO: Polaroid 복원은 makePolaroidModel(from:)에서 처리
                return nil
            }
        }
        
        // TODO: - SwiftData ARRecordModel을 기존 PolaroidModel 흐름으로 변환
        private func makePolaroidModel(from record: ARRecordModel) -> PolaroidModel? {
            guard let content = record.content else { return nil }
            
            switch content {
            case .postIt:
                return nil
            case .polaroid(let text, let imageData):
                return PolaroidModel(
                    text: text,
                    authorName: record.nickName,
                    dateString: record.createdAt.formatted(date: .abbreviated, time: .omitted),
                    image: UIImage(data: imageData)
                )
            }
        }
        
        // TODO: - ARWorldMap anchor 매칭 전에도 저장된 transform으로 PostIt/Polaroid fallback 복원
        func restorePostItsFromSavedTransforms() {
            for record in postItRecords {
                guard !restoredRecordIDs.contains(record.id),
                      let transformData = record.transformData,
                      let transform = DataManager.shared.decodeTransform(from: transformData) else { continue }
                
                restoredRecordIDs.insert(record.id)
                
                Task { @MainActor in
                    if let postItModel = makePostItModel(from: record) {
                        // ARWorldMap relocalization 전에도 저장된 transform 위치에 PostIt을 표시
                        print("[PostIt Restore] transform fallback 복원 anchorID: \(record.anchorID), recordID: \(record.id)")
                        ARManager.shared.restorePostIt(at: transform, model: postItModel)
                    } else if let polaroidModel = makePolaroidModel(from: record) {
                        // ARWorldMap relocalization 전에도 저장된 transform 위치에 Polaroid를 표시
                        print("[Polaroid Restore] transform fallback 복원 anchorID: \(record.anchorID), recordID: \(record.id)")
                        ARManager.shared.restorePolaroid(at: transform, model: polaroidModel)
                    }
                }
            }
        }
        
        // TODO: - relocalization 시간을 준 뒤 PostIt/Polaroid transform fallback 복원 예약
        func scheduleFallbackRestoreIfNeeded() {
            guard !didScheduleFallbackRestore else { return }
            didScheduleFallbackRestore = true
            
            Task { @MainActor in
                // ARWorldMap relocalization과 anchor 복원을 먼저 기다린 뒤 PostIt/Polaroid fallback 복원
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                self.restorePostItsFromSavedTransforms()
            }
        }
        
        // 도형 터치시 다시 메모로 돌아가는 핸들탭 <- 카린 추가
        @objc func handleTap(_ sender: UITapGestureRecognizer) {
            guard let arView = sender.view as? ARView else { return }
            let point = sender.location(in: arView)

            if let hit = arView.entity(at: point) {
                if ARManager.shared.ungroupIfTapped(hit) {
                    print("🔵 그룹 풀림")
                    return
                }
            }
            print("🔵 탭했지만 그룹 아님")
        }
        
    }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator()
    }
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        arView.automaticallyConfigureSession = false
        
        ARManager.shared.arView = arView
        arView.session.delegate = context.coordinator
        context.coordinator.postItRecords = postItRecords
        // ARSession 시작 시 저장 데이터 확인용 로그
        print("[ARSession] 시작 postItRecordCount: \(postItRecords.count), worldMapDataSize: \(worldMapData?.count ?? 0) bytes")
        runARSession(on: arView, worldMapData: worldMapData)
        context.coordinator.appliedWorldMapDataSize = worldMapData?.count
        context.coordinator.scheduleFallbackRestoreIfNeeded()
        updateDebugOptions(on: arView)
        setupCoachingOverlay(for: arView, context: context)
        
//        arView.environment.sceneUnderstanding.options.insert(.occlusion)
        
        // 도형 탭으로 그룹 풀기 <- 카린 추가
        let tap = UITapGestureRecognizer(target: context.coordinator,
                                         action: #selector(Coordinator.handleTap(_:)))
        arView.addGestureRecognizer(tap)
        
        
        
        return arView
    }
    
    func updateUIView(_ arView: ARView, context: Context) {
        context.coordinator.postItRecords = postItRecords
        
//        if context.coordinator.appliedWorldMapData != worldMapData {
//            // 저장된 ARWorldMap이 준비되면 기존 ARSession 흐름에 initialWorldMap만 주입해서 재시작
//            runARSession(on: arView, worldMapData: worldMapData)
//            context.coordinator.appliedWorldMapData = worldMapData
//            context.coordinator.restoredAnchorIDs.removeAll()
//            context.coordinator.restoredRecordIDs.removeAll()
//            context.coordinator.restorePostItsFromSavedTransforms()
//        }
        
        // ARSession 재시작은 앱 진입 시 1회만 수행하고, 업데이트에서는 복원 예약만 유지
        context.coordinator.scheduleFallbackRestoreIfNeeded()
        
        updateDebugOptions(on: arView)
    }
    
    private func runARSession(on arView: ARView, worldMapData: Data?) {
        let configuration = ARWorldTrackingConfiguration()
        
        // 바닥과 벽면 평면 감지 활성화
        configuration.planeDetection = [.horizontal, .vertical]
        configuration.isCollaborationEnabled = true // multipeer 기술을 위해 추가
        if let worldMapData,
           let worldMap = DataManager.shared.decodeWorldMap(from: worldMapData) {
            // 저장된 ARWorldMap을 initialWorldMap으로 넣어 앱 재실행 후 같은 공간을 복원
            configuration.initialWorldMap = worldMap
        }
        
        // Pro 기기용 Scene Reconstruction 및 디버그 옵션 적용 (LiDAR)
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            configuration.sceneReconstruction = .mesh
        }
        
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentationWithDepth) {
            // 지원 가능하면 깊이까지 정밀 인식
            configuration.frameSemantics.insert(.personSegmentationWithDepth)
        } else if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentation) {
            // 지원 안되면 일반 personSegmentation
            configuration.frameSemantics.insert(.personSegmentation)
        }
        
        arView.session.delegate = ARManager.shared // 💡 multipeer 기술을 위해 델리게이트 연결
        let runOptions: ARSession.RunOptions = [.resetTracking, .removeExistingAnchors]
        arView.session.run(configuration, options: runOptions)
    }
    
    private func updateDebugOptions(on arView: ARView) {
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            if isMeshVisible {
                arView.debugOptions.insert(.showSceneUnderstanding)
            } else {
                arView.debugOptions.remove(.showSceneUnderstanding)
            }
        }
    }
    
    private func setupCoachingOverlay(for arView: ARView, context: Context) {
        let coachingOverlay = ARCoachingOverlayView()
        
        coachingOverlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        // TODO: 어떤 걸 인식할 때까지 코칭뷰를 띄워야할까?
        // [.anyPlane, .tracking, .horizontalPlane, .verticalPlane, .geoTracking]
        coachingOverlay.goal = .anyPlane
        coachingOverlay.session = arView.session
        
        coachingOverlay.delegate = context.coordinator
        
        arView.addSubview(coachingOverlay)
        
        // MARK: 빼야함..?ㅜ
//        coachingOverlay.setActive(true, animated: true)
    }
}
