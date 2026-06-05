//
//  AR+Collaboration.swift
//  ARchive
//
//  Created by DS on 6/5/26.
//

import ARKit
import RealityKit
import Foundation

extension ARManager {
    
    // MARK: - 📡 [1] ARKit 순수 공간 지도 커밋 및 분기 송신
    func session(_ session: ARSession, didOutputCollaborationData data: ARSession.CollaborationData) {
            guard let encodedData = try? NSKeyedArchiver.archivedData(withRootObject: data, requiringSecureCoding: true) else { return }
            
            let isCritical = (data.priority == .critical)
            
            // ❌ 기존 코드 (에러 발생)
            // MultipeerManager.shared.sendToAllPeers(encodedData, reliably: isCritical)
            
            // ✅ 수정된 코드 (sendData로 변경!)
            MultipeerManager.shared.sendData(encodedData, reliably: isCritical)
        }
    
    // 수신한 네트워크 바이트를 내 AR 엔진 세션에 실시간 업데이트
    func receiveCollaborationData(_ collaborationData: ARSession.CollaborationData) {
        arView?.session.update(with: collaborationData)
    }
    
    // MARK: - 📌 [2] 원격 주파수 이정표 수신 및 문자열 압축 해제 처리소
    func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        guard let arView = arView else { return }
        print("🔔 [AR킷 시스템] 새로운 이정표 \(anchors.count)개 동기화 감지 완료.")
        
        for anchor in anchors {
            guard let name = anchor.name else { continue }
            
            // 🚨 [무한 루프 방지 필터] 내가 내 폰에서 화면 터치로 직접 생성한 앵커라면,
            // 이미 placePostIt() 함수에서 선제 렌더링을 끝냈으므로 중복 생성을 막기 위해 패스합니다.
            if let anchorSessionID = anchor.sessionIdentifier,
               anchorSessionID == arView.session.identifier {
                continue
            }
            
            // 이미 화면에 그려진 인스턴스 식별자 목록에 있다면 중복 처리 제외
            if renderedAnchorIDs.contains(anchor.identifier) {
                continue
            }
            
            // 👥 케이스 A: 상대방의 물리적 위치 앵커가 잡힌 경우 (방법 1의 핵심 조건)
            if let participantAnchor = anchor as? ARParticipantAnchor {
                renderedAnchorIDs.insert(anchor.identifier)
                print("🔗 [AR+Collaboration] 🥳 상대방과의 동기화 명찰(ARParticipantAnchor) 확보 성공!")
                
                let anchorEntity = AnchorEntity(anchor: participantAnchor)
                let sphere = ModelEntity(mesh: MeshResource.generateSphere(radius: 0.03), materials: [SimpleMaterial(color: .green, isMetallic: true)])
                anchorEntity.addChild(sphere)
                arView.scene.addAnchor(anchorEntity)
                continue
            }
            
            // 🎁 케이스 B: 파이프라인을 타고 넘어온 초경량 압축 포스트잇 해독
            if name.hasPrefix("postit|") {
                renderedAnchorIDs.insert(anchor.identifier)
                
                // 파이프(|) 기호로 잘라 문자열 배열로 해체
                let parts = name.components(separatedBy: "|")
                // index: 0 -> "postit", 1 -> text, 2 -> authorName, 3 -> colorName
                if parts.count >= 4 {
                    let text = parts[1]
                    let author = parts[2]
                    let color = parts[3]
                    
                    print("🎨 [AR+Collaboration] 파이프 압축 해제 성공 ➡️ 상대방의 포스트잇을 화면에 고정합니다. (작성자: \(author))")
                    
                    let model = PostItModel(text: text, authorName: author, dateString: "", colorName: color)
                    if let postItEntity = AREntityFactory.createPostItEntity(from: model) {
                        postItEntity.position = [0, 0.005, 0]
                        
                        // 💡 중요: 맨땅 좌표가 아니라 ARKit이 실시간으로 동기화해주는 Native Anchor 위에 탑승시킵니다.
                        let anchorEntity = AnchorEntity(anchor: anchor)
                        anchorEntity.addChild(postItEntity)
                        arView.scene.addAnchor(anchorEntity)
                    }
                }
            }
            
            // 📸 케이스 C: 파이프라인을 타고 넘어온 초경량 압축 폴라로이드 해독
            else if name.hasPrefix("polaroid|") {
                renderedAnchorIDs.insert(anchor.identifier)
                
                let parts = name.components(separatedBy: "|")
                // index: 0 -> "polaroid", 1 -> imageText/ID, 2 -> authorName
                if parts.count >= 3 {
                    let imageText = parts[1]
                    let author = parts[2]
                    
                    print("📸 [AR+Collaboration] 파이프 압축 해제 성공 ➡️ 상대방의 폴라로이드를 화면에 고정합니다. (작성자: \(author))")
                    
                    let model = PolaroidModel(text: imageText, authorName: author, dateString: "")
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
}
