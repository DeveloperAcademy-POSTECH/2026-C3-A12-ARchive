//
//  ARManager.swift
//  ARchive
//
//  Created by 김나영 on 6/1/26.
//

// ARManager.swift
import RealityKit
import UIKit
import simd
internal import ARKit

class ARManager: NSObject, ARSessionDelegate { // 💡 NSObject 및 세션 델리게이트 채택 필수
    static let shared = ARManager()
    weak var arView: ARView?
    
    private var renderedAnchorIDs = Set<UUID>()
    private var logCounter: Int = 0
    private var sessionIDObservation: NSKeyValueObservation?
    
    private override init() {
        super.init()
    }
    
    func setupSessionIDObservation(for session: ARSession) {
        sessionIDObservation = session.observe(\.identifier, options: [.new]) { _, change in
            print("🚨 [AR킷] 내 디바이스 고유 세션 ID 변동 감지 ➡️ 동료들에게 재송신 전개")
            MultipeerManager.shared.sendARSessionID()
        }
    }
    
    func getMySessionIDString() -> String? {
        return arView?.session.identifier.uuidString
    }
    
    // MARK: - 📡 [1] ARKit 공간 지도 데이터 자동 송수신부
    
    // 내 폰이 공간을 스캔하면서 구워낸 메쉬 지도 조각이 출력될 때마다 호출되는 함수
    func session(_ session: ARSession, didOutputCollaborationData data: ARSession.CollaborationData) {
        logCounter += 1
        if logCounter >= 300 {
            let priorityString = data.priority == .critical ? "🚨 CRITICAL (치명적)" : "🍃 NORMAL (일반)"
            print("🧱 [AR킷 엔진] 3D 공간 메쉬 지도 스트리밍 데이터 가공 완료... [우선순위: \(priorityString)]")
            logCounter = 0
        }
        
        guard let encodedData = try? NSKeyedArchiver.archivedData(withRootObject: data, requiringSecureCoding: true) else { return }
        
        let isCritical = (data.priority == .critical)
        MultipeerManager.shared.sendToAllPeers(encodedData, reliably: isCritical)
    }
    
    // 수신소에서 낚아챈 데이터 바이트를 내 ARView 공간 세션에 직접 주입 및 병합
    func receiveCollaborationData(_ data: Data) {
        if let collaborationData = try? NSKeyedUnarchiver.unarchivedObject(ofClass: ARSession.CollaborationData.self, from: data) {
            arView?.session.update(with: collaborationData)
        }
    }
    
    // MARK: - 📌 [2] AR 시스템 이정표 감지 및 3D 그래픽 자동 도킹
    func session(_ session: ARSession, didAdd anchors: [ARAnchor]) {
        guard let arView = arView else { return }
        print("🔔 [AR킷 시스템] didAdd 감지 레이더 발동! 새로운 이정표 \(anchors.count)개 포착 성공.")
        
        for anchor in anchors {
            // 💡 [추가] 이미 내 화면에 그려진 앵커라면 무시하고 넘어갑니다! (유령 중복 방지)
            if renderedAnchorIDs.contains(anchor.identifier) {
                continue
            }
            
            // 👤 분기 A: 상대방 위치 (ParticipantAnchor)
            if let participantAnchor = anchor as? ARParticipantAnchor {
                renderedAnchorIDs.insert(anchor.identifier) // 명단에 등록
                
                let anchorEntity = AnchorEntity(anchor: participantAnchor)
                let sphere = ModelEntity(mesh: MeshResource.generateSphere(radius: 0.03), materials: [SimpleMaterial(color: .green, isMetallic: true)])
                anchorEntity.addChild(sphere)
                arView.scene.addAnchor(anchorEntity)
                continue
            }
            
            // 🎁 분기 B: 포스트잇
            if anchor.name == "StickyNoteAnchor" {
                renderedAnchorIDs.insert(anchor.identifier) // 명단에 등록
                
                let stickyNote = StickyNoteEntity()
                stickyNote.position = [0, 0.03, 0]
                
                let anchorEntity = AnchorEntity(anchor: anchor)
                anchorEntity.addChild(stickyNote)
                arView.scene.addAnchor(anchorEntity)
            }
        }
    }
    
    // MARK: - 🛠️ [3] 유저 폰 인터랙션 파트
    func getTransform(at screenPoint: CGPoint) -> simd_float4x4? {
        guard let arView = arView else { return nil }
        let results = arView.raycast(from: screenPoint, allowing: .estimatedPlane, alignment: .any)
        return results.first?.worldTransform
    }
    
    func placePostIt(at transform: simd_float4x4) {
        guard let arView = arView else { return }
        
        // 🚨 절대 금지: scene.addAnchor를 직접 하면 내 화면에만 그려지고 멀티피어로 안 날아갑니다!
        // 철저하게 AR킷 정식 명표를 달아 시스템 세션에 추가해 주어야 공중으로 주파수가 스트리밍됩니다.
        let arAnchor = ARAnchor(name: "StickyNoteAnchor", transform: transform)
        arView.session.add(anchor: arAnchor)
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    func session(_ session: ARSession, didRemove anchors: [ARAnchor]) {
        for anchor in anchors {
            // 그려진 명단에서 삭제
            renderedAnchorIDs.remove(anchor.identifier)
            
            // (참고: ARKit은 session에서 anchor가 remove되면,
            // 그 anchor에 연결된 AnchorEntity를 화면에서 자동으로 지워줍니다.)
        }
        print("🧹 [AR킷 시스템] 앵커 \(anchors.count)개 원격 삭제 동기화 완료")
    }
    
    func removeAnchors(for sessionID: String) {
        guard let frame = arView?.session.currentFrame else { return }
        for anchor in frame.anchors {
            if anchor.sessionIdentifier?.uuidString == sessionID {
                arView?.session.remove(anchor: anchor)
                print("🧹 [엔진 청소] 이탈한 동료의 3D 잔해물 원격 삭제 스크럽 완료")
            }
        }
    }
    
    func pauseSession() { arView?.session.pause() }
    func resumeSession() {
        guard let arView = arView, let configuration = arView.session.configuration else { return }
        arView.session.run(configuration)
    }
}
