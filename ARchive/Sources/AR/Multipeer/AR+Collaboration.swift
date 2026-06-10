import ARKit
import RealityKit
import Foundation

extension ARManager {
    
    // MARK: - 📡 네트워크 동기화
    func session(_ session: ARSession, didOutputCollaborationData data: ARSession.CollaborationData) {
        guard let encodedData = try? NSKeyedArchiver.archivedData(withRootObject: data, requiringSecureCoding: true) else { return }
        MultipeerManager.shared.sendData(encodedData, reliably: data.priority == .critical)
    }
    
    func receiveCollaborationData(_ collaborationData: ARSession.CollaborationData) {
        arView?.session.update(with: collaborationData)
    }
    
    // MARK: - 📌 앵커 처리 루프 (함수 분리형)
    func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        guard let arView = arView else { return }
        
        for anchor in anchors {
            // 중복 및 본인 앵커 필터링
            if anchor.sessionIdentifier == arView.session.identifier || renderedAnchorIDs.contains(anchor.identifier) { continue }
            guard let name = anchor.name else { continue }
            
            // 👥 케이스 A: 상대방 위치 감지 시 '공유 준비 완료' 상태로 전환
            if anchor is ARParticipantAnchor {
                renderedAnchorIDs.insert(anchor.identifier)
                processParticipantAnchor(anchor)
                
                // 💡 [우선순위 2 해결] 공간 동기화 완료 상태 업데이트
                DispatchQueue.main.async {
                    // ARSceneViewModel에 접근하여 공유 준비 완료 알림
                    // (ViewModel 인스턴스가 전역 혹은 싱글톤으로 관리되고 있다면 이 방식 사용)
                    // 만약 ARSceneViewModel이 뷰마다 생성된다면, NotificationCenter를 사용하는 것을 권장합니다.
                    NotificationCenter.default.post(name: NSNotification.Name("ARSpaceSynced"), object: nil)
                }
            }
            // 🎁 케이스 B: 포스트잇
            else if name.hasPrefix("postit|") {
                processPostItAnchor(anchor, name: name)
            }
            // 📸 케이스 C: 폴라로이드
            else if name.hasPrefix("polaroid|") {
                processPolaroidAnchor(anchor, name: name)
            }
        }
    }
    
    // MARK: - 개별 처리 함수 (유지보수성 향상)
    private func processParticipantAnchor(_ anchor: ARAnchor) {
        let anchorEntity = AnchorEntity(anchor: anchor)
        let sphere = ModelEntity(mesh: .generateSphere(radius: 0.03), materials: [SimpleMaterial(color: .green, isMetallic: true)])
        anchorEntity.addChild(sphere)
        arView?.scene.addAnchor(anchorEntity)
    }
    
    private func processPostItAnchor(_ anchor: ARAnchor, name: String) {
        renderedAnchorIDs.insert(anchor.identifier)
        let parts = name.components(separatedBy: "|")
        if parts.count >= 4 {
            let model = PostItModel(text: parts[1], authorName: parts[2], dateString: "", colorName: parts[3])
            if let entity = AREntityFactory.createPostItEntity(from: model) {
                entity.position = [0, 0.005, 0]
                let anchorEntity = AnchorEntity(anchor: anchor)
                anchorEntity.addChild(entity)
                arView?.scene.addAnchor(anchorEntity)
            }
        }
    }
    
    private func processPolaroidAnchor(_ anchor: ARAnchor, name: String) {
        renderedAnchorIDs.insert(anchor.identifier)
        let parts = name.components(separatedBy: "|")
        
        // 파이프(|)로 쪼갠 조각이 4개(polaroid, ID, 작성자, 텍스트)인지 확인합니다.
        if parts.count >= 5 { // 💡 5개 조각 확인
            let imageID = parts[1]
            let author = parts[2]
            let textContent = parts[3]
            let dateContent = parts[4] // 💡 5번째 조각(날짜) 추출!
            
            if let image = ImageSyncManager.shared.imageCache[imageID] {
                // 💡 빈 칸 대신 꺼내온 dateContent를 쏙 넣어줍니다.
                let model = PolaroidModel(text: textContent, authorName: author, dateString: dateContent, image: image)
                if let entity = AREntityFactory.createPolaroidEntity(from: model) {
                    entity.position = [0, 0.005, 0]
                    let anchorEntity = AnchorEntity(anchor: anchor)
                    anchorEntity.addChild(entity)
                    arView?.scene.addAnchor(anchorEntity)
                }
            } else {
                ImageSyncManager.shared.pendingPolaroidAnchors[imageID] = anchor
            }
        }
    }
}
