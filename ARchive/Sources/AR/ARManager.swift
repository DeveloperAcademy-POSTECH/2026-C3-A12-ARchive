//
//  ARManager.swift
//  ARchive
//
//  Created by 김나영 on 6/1/26.
//


import RealityKit
import ARKit
import UIKit
import simd

@MainActor
class ARManager {
    static let shared = ARManager()
    weak var arView: ARView?
    
    func getTransform(at screenPoint: CGPoint) -> simd_float4x4? {
        guard let arView = arView else { return nil }
        let results = arView.raycast(from: screenPoint, allowing: .estimatedPlane, alignment: .any)
        
        return results.first?.worldTransform
    }
    
    // 포스트잇 부착 함수
    func placePostIt(at transform: simd_float4x4, model: PostItModel) -> UUID? {
        guard let arView = arView else { return nil}
        
        guard let postItEntity = AREntityFactory.createPostItEntity(from: model) else { return nil }
        
        postItEntity.position = [0, 0.005, 0]
        
        // 실제 ARAnchor identifier를 SwiftData anchorID로 저장
        let arAnchor = ARAnchor(transform: transform)
        arView.session.add(anchor: arAnchor)
        
        // 세션 pause 상태에서도 사용자가 방금 붙인 PostIt을 즉시 볼 수 있도록 world transform 기반 AnchorEntity 사용
        let anchor = AnchorEntity(world: transform)
        anchor.addChild(postItEntity)
        arView.scene.addAnchor(anchor)
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        return arAnchor.identifier
    }
    
    // TODO: - ARWorldMap에서 복원된 ARAnchor에 PostIt Entity 재연결
    func restorePostIt(on arAnchor: ARAnchor, model: PostItModel) {
        guard let arView = arView else { return }
        guard let postItEntity = AREntityFactory.createPostItEntity(from: model) else { return }
        
        postItEntity.position = [0, 0.005, 0]
        
        // 저장된 ARAnchor identifier와 매칭된 anchor에 PostIt Entity만 다시 부착
        let anchor = AnchorEntity(anchor: arAnchor)
        anchor.addChild(postItEntity)
        arView.scene.addAnchor(anchor)
    }
    
    // TODO: - 저장된 transform으로 PostIt Entity fallback 복원
    func restorePostIt(at transform: simd_float4x4, model: PostItModel) {
        guard let arView = arView else { return }
        guard let postItEntity = AREntityFactory.createPostItEntity(from: model) else { return }
        
        postItEntity.position = [0, 0.005, 0]
        
        // ARWorldMap anchor 매칭이 늦어질 때도 저장된 위치에 PostIt을 먼저 보여주기
        let anchor = AnchorEntity(world: transform)
        anchor.addChild(postItEntity)
        arView.scene.addAnchor(anchor)
    }
    
    // TODO: - ARWorldMap에서 복원된 ARAnchor에 Polaroid Entity 재연결
    func restorePolaroid(on arAnchor: ARAnchor, model: PolaroidModel) {
        guard let arView = arView else { return }
        guard let polaroidEntity = AREntityFactory.createPolaroidEntity(from: model) else { return }
        
        polaroidEntity.position = [0, 0.005, 0]
        
        // 저장된 ARAnchor identifier와 매칭된 anchor에 Polaroid Entity만 다시 부착
        let anchor = AnchorEntity(anchor: arAnchor)
        anchor.addChild(polaroidEntity)
        arView.scene.addAnchor(anchor)
    }
    
    // TODO: - 저장된 transform으로 Polaroid Entity fallback 복원
    func restorePolaroid(at transform: simd_float4x4, model: PolaroidModel) {
        guard let arView = arView else { return }
        guard let polaroidEntity = AREntityFactory.createPolaroidEntity(from: model) else { return }
        
        polaroidEntity.position = [0, 0.005, 0]
        
        // ARWorldMap anchor 매칭이 늦어질 때도 저장된 위치에 Polaroid를 먼저 보여주기
        let anchor = AnchorEntity(world: transform)
        anchor.addChild(polaroidEntity)
        arView.scene.addAnchor(anchor)
    }
    
    // 폴라로이드 부착 함수
    func placePolaroid(at transform: simd_float4x4, model: PolaroidModel) -> UUID?{
        guard let arView = arView else { return nil }
        
        guard let polaroidEntity = AREntityFactory.createPolaroidEntity(from: model) else { return nil}
        
        polaroidEntity.position = [0, 0.005, 0]
        
        // 실제 ARAnchor identifier를 SwiftData anchorID로 저장
        let arAnchor = ARAnchor(transform: transform)
        arView.session.add(anchor: arAnchor)
        
        // 세션 pause 상태에서도 사용자가 방금 붙인 Polaroid를 즉시 볼 수 있도록 world transform 기반 AnchorEntity 사용
        let anchor = AnchorEntity(world: transform)
        anchor.addChild(polaroidEntity)
        arView.scene.addAnchor(anchor)
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        return arAnchor.identifier
        
    }
    
    func pauseSession() {
        arView?.session.pause()
    }
    
    func resumeSession() {
        guard let arView = arView, let configuration = arView.session.configuration else { return }
        
        arView.session.run(configuration)
    }
    
    // TODO: - 테스트용 ARWorldMap 초기화 후 새 ARSession 시작
    func resetSessionForNewSpaceTest() {
        guard let arView = arView else { return }
        
        // 화면에 남아있는 기존 RealityKit anchor들을 제거해서 새 공간 테스트 화면으로 정리
        for anchor in Array(arView.scene.anchors) {
            arView.scene.removeAnchor(anchor)
        }
        
        let configuration = ARWorldTrackingConfiguration()
        
        // 기존 ARViewContainer의 평면 감지 설정 유지
        configuration.planeDetection = [.horizontal, .vertical]
        
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            configuration.sceneReconstruction = .mesh
        }
        
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentationWithDepth) {
            configuration.frameSemantics.insert(.personSegmentationWithDepth)
        } else if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentation) {
            configuration.frameSemantics.insert(.personSegmentation)
        }
        
        let runOptions: ARSession.RunOptions = [.resetTracking, .removeExistingAnchors]
        arView.session.run(configuration, options: runOptions)
        print("[ARSession] 테스트용 새 공간 세션 시작")
    }
}
