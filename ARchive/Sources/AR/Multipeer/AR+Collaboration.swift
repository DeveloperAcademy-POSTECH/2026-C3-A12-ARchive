// AR+Collaboration.swift
import ARKit
import RealityKit

extension ARManager {
    
    // 💡 애플 샘플과 동일한 하이브리드 우선순위 전송
    func session(_ session: ARSession, didOutputCollaborationData data: ARSession.CollaborationData) {
        guard let encodedData = try? NSKeyedArchiver.archivedData(withRootObject: data, requiringSecureCoding: true) else { return }
        
        let isCritical = (data.priority == .critical)
        MultipeerManager.shared.sendData(encodedData, reliably: isCritical)
    }
    
    func receiveCollaborationData(_ collaborationData: ARSession.CollaborationData) {
        arView?.session.update(with: collaborationData)
    }
    
    // 수신부 (상대방이 보낸 앵커를 내 화면에 그리기)
    func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        guard let arView = arView else { return }
        
        for anchor in anchors {
            guard let name = anchor.name else { continue }
            
            // 👤 1. 포스트잇 앵커 수신 처리
            if name.hasPrefix("postit_") {
                if let anchorSessionID = anchor.sessionIdentifier,
                   anchorSessionID == arView.session.identifier {
                    continue
                }
                
                let jsonString = String(name.dropFirst(7))
                guard let jsonData = jsonString.data(using: .utf8),
                      let compactData = try? JSONDecoder().decode(CompactPostIt.self, from: jsonData) else { continue }
                
                print("🎨 [AR+Collaboration] 상대방이 보낸 포스트잇을 내 화면에 렌더링합니다.")
                let model = PostItModel(text: compactData.t, authorName: compactData.a, dateString: "", colorName: compactData.c)
                
                if let postItEntity = AREntityFactory.createPostItEntity(from: model) {
                    postItEntity.position = [0, 0.005, 0]
                    let anchorEntity = AnchorEntity(anchor: anchor)
                    anchorEntity.addChild(postItEntity)
                    arView.scene.addAnchor(anchorEntity)
                }
            }
            
            // 📸 2. 폴라로이드 앵커 수신 처리
            else if name.hasPrefix("polaroid_") {
                if let anchorSessionID = anchor.sessionIdentifier,
                   anchorSessionID == arView.session.identifier {
                    continue
                }
                
                let jsonString = String(name.dropFirst(9))
                guard let jsonData = jsonString.data(using: .utf8),
                      let compactData = try? JSONDecoder().decode(CompactPolaroid.self, from: jsonData) else { continue }
                
                print("📸 [AR+Collaboration] 상대방이 보낸 폴라로이드를 렌더링합니다.")
                
                // 💡 [에러 해결] 에러 메시지에 기반하여 colorName을 제거하고 필수 파라미터만 매핑했습니다.
                let model = PolaroidModel(
                    text: compactData.i,
                    authorName: compactData.a,
                    dateString: ""
                )
                
                if let polaroidEntity = AREntityFactory.createPolaroidEntity(from: model) {
                    polaroidEntity.position = [0, 0.005, 0]
                    let anchorEntity = AnchorEntity(anchor: anchor)
                    anchorEntity.addChild(polaroidEntity)
                    arView.scene.addAnchor(anchorEntity)
                }
            }
        }
    }
}
