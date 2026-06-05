//
//  AR+Collaboration.swift
//  ARchive
//
//  Created by DS on 6/5/26.
//
// AR+Collaboration.swift
import ARKit
import RealityKit

extension ARManager { // 🚨 : ARSessionDelegate를 뺐습니다!
    
    // 1. 송신부
    func session(_ session: ARSession, didOutputCollaborationData data:  ARSession.CollaborationData) {
        guard let encodedData = try? NSKeyedArchiver.archivedData(withRootObject: data, requiringSecureCoding: true) else { return }
        MultipeerManager.shared.sendData(encodedData, reliably: data.priority == .critical)
    }
    
    // 2. 수신부
    func receiveCollaborationData(_ collaborationData: ARSession.CollaborationData) {
        arView?.session.update(with: collaborationData)
    }
    
    func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
            guard let arView = arView else { return }
            
            for anchor in anchors {
                // 1. 이름표 확인: 우리가 만든 하이브리드 포스트잇 앵커가 맞나?
                guard let name = anchor.name, name.hasPrefix("postit_") else { continue }
                
                // 2. "postit_" 글자를 떼어내고 남은 JSON 텍스트 추출
                let jsonString = String(name.dropFirst(7))
                guard let jsonData = jsonString.data(using: .utf8),
                      let compactData = try? JSONDecoder().decode(CompactPostIt.self, from: jsonData) else {
                    continue
                }
                
                print("🎨 [AR+Collaboration] 화면에 포스트잇을 그립니다! (작성자: \(compactData.a))")
                
                // 3. 원래 사용하던 PostItModel로 복원
                let model = PostItModel(text: compactData.t, authorName: compactData.a, dateString: "", colorName: compactData.c)
                
                // 4. 화면에 그리기
                if let postItEntity = AREntityFactory.createPostItEntity(from: model) {
                    postItEntity.position = [0, 0.005, 0]
                    
                    let anchorEntity = AnchorEntity(anchor: anchor)
                    anchorEntity.addChild(postItEntity)
                    arView.scene.addAnchor(anchorEntity)
                }
            }
        }
}
