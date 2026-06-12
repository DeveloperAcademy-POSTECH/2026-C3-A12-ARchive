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
class ARManager: NSObject, ARSessionDelegate {
    static let shared = ARManager()
    weak var arView: ARView?
    
    var renderedAnchorIDs = Set<UUID>()
    
    var placedAnchors: [UUID: AnchorEntity] = [:]       // ← 카린 추가 (그룹화용)
    var placedItems: [PlacedItem] = []              // ← 카린 추가 (추적용)
    var groups: [ItemGroup] = []                    // ← 카린 추가 (그룹 보관용)
    
    func getTransform(at screenPoint: CGPoint) -> simd_float4x4? {
        guard let arView = arView else { return nil }
        let results = arView.raycast(from: screenPoint, allowing: .estimatedPlane, alignment: .any)
        
        return results.first?.worldTransform
    }
    
    // 포스트잇 부착 함수
    func placePostIt(at transform: simd_float4x4, model: PostItModel) -> UUID? {
        guard let arView = arView else { return nil }
        
        guard let postItEntity = AREntityFactory.createPostItEntity(from: model) else { return nil }
        
        postItEntity.position = [0, 0.005, 0]
        
        // 💡 멀티피어 상대방에게 보낼 파이프(|) 이름표 생성
        let anchorName = "postit|\(model.text)|\(model.authorName)|\(model.colorName)|\(model.dateString)"
        
        // 실제 ARAnchor identifier를 SwiftData anchorID로 저장
        let arAnchor = ARAnchor(name: anchorName, transform: transform) // 💡 이름표 추가됨
        arView.session.add(anchor: arAnchor)
        
        // 세션 pause 상태에서도 사용자가 방금 붙인 PostIt을 즉시 볼 수 있도록 world transform 기반 AnchorEntity 사용
        // (💡 네트워크 동기화를 위해 허공(world) 대신 방금 만든 arAnchor 위에 부착하도록 변경됨)
        let anchor = AnchorEntity(anchor: arAnchor)
        anchor.addChild(postItEntity)
        arView.scene.addAnchor(anchor)
        
        placedAnchors[arAnchor.identifier] = anchor // ← 카린 추가, anchorID로 찾을 수 있게 보관
        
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
        
        placedAnchors[arAnchor.identifier] = anchor     // ← 카린 추가
        registerPlacedItem(anchorID: arAnchor.identifier, transform: arAnchor.transform)  // ← 카린 추가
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
        
        placedAnchors[arAnchor.identifier] = anchor     // ← 카린 추가
        registerPlacedItem(anchorID: arAnchor.identifier, transform: arAnchor.transform)  // ← 카린 추가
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
    func placePolaroid(at transform: simd_float4x4, model: PolaroidModel) -> UUID? {
        guard let arView = arView else { return nil }
        
        // 💡 폴라로이드 이미지 멀티피어 전송 로직 추가
        guard let image = model.image else {
            print("❌ [ARManager] 폴라로이드 이미지가 없습니다. 전송을 취소합니다.")
            return nil
        }
        let imageID = UUID().uuidString
        ImageSyncManager.shared.imageCache[imageID] = image
        MultipeerManager.shared.sendImage(image, withID: imageID)
        
        // 💡 멀티피어 상대방에게 보낼 파이프(|) 이름표 생성
        let anchorName = "polaroid|\(imageID)|\(model.authorName)|\(model.text)|\(model.dateString)"
        
        guard let polaroidEntity = AREntityFactory.createPolaroidEntity(from: model) else { return nil}
        
        polaroidEntity.position = [0, 0.005, 0]
        
        // 실제 ARAnchor identifier를 SwiftData anchorID로 저장 (기존 코드를 위로 올림)
        let arAnchor = ARAnchor(name: anchorName, transform: transform)
        arView.session.add(anchor: arAnchor)
        
        // 세션 pause 상태에서도 즉시 볼 수 있도록 Anchor 연결
        // (💡 world 대신 arAnchor 사용)
        let anchor = AnchorEntity(anchor: arAnchor)
        anchor.addChild(polaroidEntity)
        arView.scene.addAnchor(anchor)
        
        placedAnchors[arAnchor.identifier] = anchor   // ← 카린 추가
        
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
        configuration.isCollaborationEnabled = true
        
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
    
    // (충돌) 근처 물체 좌표 확인
    func isSpaceOccupied(at screenPoint: CGPoint) -> Bool {
        guard let arView = arView else { return false }
        
        // 유저가 손을 뗀 2D 화면 좌표 아래에 이미 어떤 3D 물체가 존재하는지 확인
        if let hitEntity = arView.entity(at: screenPoint) {
            print("터치한 위치에 이미 물체 감지")
            return true
        }
        
        return false // 빈 공간
    }
}

// 이 아래 모두 <- 카린 추가
extension ARManager {

    private static let groupRadius: Float = 0.5   // 50cm

    // 포스트잇/폴라로이드 배치 시 호출 — 추적 시작
    func registerPlacedItem(anchorID: UUID, transform: simd_float4x4) {
        // 이미 등록된 anchorID면 무시 (중복 방지)
            if placedItems.contains(where: { $0.anchorID == anchorID }) {
                return
            }
        
        let item = PlacedItem(anchorID: anchorID, transform: transform)
        placedItems.append(item)
        print("📍 항목 등록됨 (총 \(placedItems.count)개)")
    }

    func checkAllReady() {
        // 아직 안 묶인 항목들만 대상
        let active = placedItems.filter { !$0.isGrouped }
        guard let base = active.first else {
            print("🔍 active 없음")
            return
        }

        let group = active.filter { item in
            simd_distance(base.worldPosition, item.worldPosition) <= ARManager.groupRadius
        }
        print("🔍 active:\(active.count) group:\(group.count) ready:\(group.filter{$0.isReady}.count)")  // ← 추가

        guard group.count >= 2, group.allSatisfy({ $0.isReady }) else { return }
        
        print("✅ 묶기 실행")                                  // ← 추가
        groupNearby(group)
    }

    func groupNearby(_ group: [PlacedItem]) {
        guard let arView = arView else { return }

        // 1) 묶일 항목들을 모두 숨김 (anchorID로 앵커를 찾아 화면에서 제거)
        for item in group {
            item.isGrouped = true
            if let anchor = placedAnchors[item.anchorID] {
                anchor.removeFromParent() // 화면에서 숨김 (보관은 유지)
            }
        }

        // 2) 묶음의 정중앙 계산
        var sum = SIMD3<Float>(0, 0, 0)
        for item in group { sum += item.worldPosition }
        let center = sum / Float(group.count)

        // 3) 중앙에 구체 생성 (재활용)
        let sphere = ModelEntity(
            mesh: .generateSphere(radius: 0.03),
            materials: [SimpleMaterial(color: .white.withAlphaComponent(0.5), isMetallic: true)]
        )
        sphere.generateCollisionShapes(recursive: false)

        let anchor = AnchorEntity(world: center)
        anchor.addChild(sphere)
        arView.scene.addAnchor(anchor)

        // ── 둥둥 애니메이션 (재활용) ──
        let floatFrames: [Transform] = [
            Transform(translation: [0, 0.04, 0]),
            Transform(translation: [0, 0.08, 0]),
            Transform(translation: [0, 0.04, 0])
        ]
        let floatAnim = SampledAnimation(frames: floatFrames, frameInterval: 1.5, bindTarget: .transform)
        if let animation = try? AnimationResource.generate(with: floatAnim.repeatingForever()) {
            sphere.playAnimation(animation)
        }

        // 4) 그룹 정보 보관
        let groupObj = ItemGroup(members: group, anchor: anchor)
        groups.append(groupObj)
    }

    func ungroupIfTapped(_ entity: Entity) -> Bool {
        for group in groups {
            if belongs(entity, to: group.anchor) {
                ungroup(group)
                return true
            }
        }
        return false
    }

    private func belongs(_ entity: Entity, to anchor: AnchorEntity) -> Bool {
        var current: Entity? = entity
        while let e = current {
            if e == anchor { return true }
            current = e.parent
        }
        return false
    }

    private func ungroup(_ group: ItemGroup) {
        // 1) 구체 제거
        group.anchor.removeFromParent()

        // 2) 숨겼던 항목들을 화면에 다시 추가
        for item in group.members {
            item.isGrouped = false
            item.restartTimer()                       // ← 추가: 5초 타이머 다시 시작
            if let anchor = placedAnchors[item.anchorID] {
                arView?.scene.addAnchor(anchor)   // 보관해둔 앵커를 다시 표시
            }
        }

        // 3) 그룹 목록에서 제거
        groups.removeAll { $0 === group }
    }
}
