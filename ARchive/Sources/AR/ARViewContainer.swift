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
    let spaceID: UUID?
    let worldMapData: Data?
    let postItRecords: [ARRecordModel]
    
    init(isMeshVisible: Bool, spaceID: UUID? = nil, worldMapData: Data? = nil, postItRecords: [ARRecordModel] = []) {
        self.isMeshVisible = isMeshVisible
        self.spaceID = spaceID
        self.worldMapData = worldMapData
        self.postItRecords = postItRecords
    }
    
    class Coordinator: NSObject, ARCoachingOverlayViewDelegate, ARSessionDelegate {
        // TODO: - 현재 ARSession에 적용된 ARSpaceModel id를 저장해 공간 변경 시 세션을 다시 시작
        var appliedSpaceID: UUID?
        var appliedWorldMapDataSize: Int?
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
                        // 저장된 anchorID와 복원된 ARAnchor.identifier가 일치할 때 PostIt, Polaroid 재생성
                        print("[PostIt Restore] ARAnchor 매칭 복원 anchorID: \(anchor.identifier), recordID: \(record.id)")
                        ARManager.shared.restorePostIt(on: anchor, model: postItModel)
                    } else if let polaroidModel = makePolaroidModel(from: record) {
                        print("[Polaroid Restore] ARAnchor 매칭 복원 anchorID: \(anchor.identifier), recordID: \(record.id)")
                        ARManager.shared.restorePolaroid(on: anchor, model: polaroidModel)
                    }
                }
            }
            Task { @MainActor in
                // TODO: - 복원용 Coordinator가 delegate를 유지하면서 기존 Multipeer 앵커 처리도 ARManager로 전달
                ARManager.shared.session(session, didAdd: anchors)
            }
        }
        
        func session(_ session: ARSession, didOutputCollaborationData data: ARSession.CollaborationData) {
            Task { @MainActor in
                // TODO: - ARSession delegate 단일 제약 때문에 Multipeer collaboration data를 ARManager로 전달
                ARManager.shared.session(session, didOutputCollaborationData: data)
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
                //Polaroid 복원은 makePolaroidModel에서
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
        // TODO: - 최초 적용된 공간 id 저장
        context.coordinator.appliedSpaceID = spaceID
        context.coordinator.appliedWorldMapDataSize = worldMapData?.count
        updateDebugOptions(on: arView)
        setupCoachingOverlay(for: arView, context: context)
        
        arView.environment.sceneUnderstanding.options.insert(.occlusion)
        
        // 도형 탭으로 그룹 풀기 <- 카린 추가
        let tap = UITapGestureRecognizer(target: context.coordinator,
                                         action: #selector(Coordinator.handleTap(_:)))
        arView.addGestureRecognizer(tap)
        
        
        
        return arView
    }
    
    func updateUIView(_ arView: ARView, context: Context) {
        context.coordinator.postItRecords = postItRecords

        if context.coordinator.appliedSpaceID != spaceID {
            // TODO: - 새 ARSpaceModel로 바뀌면 이전 공간의 worldMap/records가 남지 않도록 ARSession 재시작
            runARSession(on: arView, worldMapData: worldMapData)
            context.coordinator.appliedSpaceID = spaceID
            context.coordinator.appliedWorldMapDataSize = worldMapData?.count
            context.coordinator.restoredAnchorIDs.removeAll()
            context.coordinator.restoredRecordIDs.removeAll()
            context.coordinator.didScheduleFallbackRestore = false
        }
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
        } else {
            print("[ARSession] 저장된 ARWorldMap 없음 - anchor 기반 복원 대기 불가")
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
