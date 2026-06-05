// MultipeerManager.swift
import MultipeerConnectivity
import ARKit
import SwiftUI
internal import Combine // 💡 접근 레벨 에러 해결

@Observable
class MultipeerManager: NSObject, MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate {
    
    static let shared = MultipeerManager()
    private var lastEmptyPeerLogTime: Date = Date.distantPast
    private let serviceType = "ar-collab"
    private let myPeerId = MCPeerID(displayName: UIDevice.current.name)
    
    var session: MCSession!
    private var advertiser: MCNearbyServiceAdvertiser!
    private var browser: MCNearbyServiceBrowser!
    
    var onCollaborationDataReceived: ((ARSession.CollaborationData) -> Void)?
    var onDataReceived: ((Data) -> Void)?
    
    var connectedPeers: [MCPeerID] {
        session.connectedPeers
    }

    override init() {
        super.init()
        session = MCSession(peer: myPeerId, securityIdentity: nil, encryptionPreference: .required)
        session.delegate = self
        
        advertiser = MCNearbyServiceAdvertiser(peer: myPeerId, discoveryInfo: nil, serviceType: serviceType)
        advertiser.delegate = self
        advertiser.startAdvertisingPeer()
        
        browser = MCNearbyServiceBrowser(peer: myPeerId, serviceType: serviceType)
        browser.delegate = self
        browser.startBrowsingForPeers()
    }
    
    func sendData(_ data: Data, reliably: Bool = true) {
        guard !session.connectedPeers.isEmpty else {
            let now = Date()
            if now.timeIntervalSince(lastEmptyPeerLogTime) > 2.0 {
                print("⚠️ [Multipeer] 보낼 데이터가 있지만 연결된 동료가 없습니다!")
                lastEmptyPeerLogTime = now
            }
            return
        }
        
        do {
            try session.send(data, toPeers: session.connectedPeers, with: reliably ? .reliable : .unreliable)
            
            // 💡 [차이점 1] 자잘한 657바이트 송신 로그는 숨기고, 확실한 전송(TCP)이나 대형 데이터만 출력합니다.
            if reliably || data.count > 50000 {
                print("✅ [Multipeer] 중요 데이터 전송 완료! (크기: \(data.count) bytes)")
            }
        } catch {
            print("❌ [Multipeer] 데이터 전송 실패: \(error.localizedDescription)")
        }
    }
    
    // MARK: - MCSessionDelegate
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
            
            // 오직 '공간 지도(CollaborationData)'만 받아서 ARManager로 넘기면 끝입니다!
            if let collaborationData = try? NSKeyedUnarchiver.unarchivedObject(ofClass: ARSession.CollaborationData.self, from: data) {
                
                if collaborationData.priority == .critical || data.count > 50000 {
                    print("🧱 [Multipeer] 🚨 중요 공간 지도 수신 성공! (크기: \(data.count) bytes)")
                }
                
                DispatchQueue.main.async {
                    ARManager.shared.receiveCollaborationData(collaborationData)
                }
            }
            
            // 💡 기존에 있던 do-catch 문 (NetworkMessage 디코딩 및 isRemote 관련 로직)은
            // 하이브리드 ARKit 엔진이 알아서 처리하므로 전부 삭제했습니다!
        }
//    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
//        
//        // 1. 공간 데이터 수신인지 확인
//        if let collaborationData = try? NSKeyedUnarchiver.unarchivedObject(ofClass: ARSession.CollaborationData.self, from: data) {
//            
//            // 💡 [차이점 2] 수많은 657바이트 수신 로그는 숨기고, 중요한 지도 병합 데이터만 출력합니다.
//            if collaborationData.priority == .critical || data.count > 50000 {
//                print("🧱 [Multipeer] 🚨 중요 공간 지도 수신 성공! (크기: \(data.count) bytes)")
//            }
//            
//            DispatchQueue.main.async {
//                ARManager.shared.receiveCollaborationData(collaborationData)
//            }
//            return
//        }
//        
//        // 2. 포스트잇/폴라로이드 데이터 수신 및 해독 시도
//        do {
//            let message = try JSONDecoder().decode(NetworkMessage.self, from: data)
//            print("📩 [Multipeer] \(peerID.displayName)님으로부터 오브젝트 데이터 수신!")
//            
//            DispatchQueue.main.async {
//                switch message {
//                case .postIt(let sharedPostIt):
//                    print("📝 [Multipeer] 포스트잇 도착! (작성자: \(sharedPostIt.authorName)) ARManager에게 전달합니다.")
//                    let transform = simd_float4x4(array: sharedPostIt.transform)
//                    let model = PostItModel(text: sharedPostIt.text, authorName: sharedPostIt.authorName, dateString: "", colorName: sharedPostIt.colorName)
//                    
//                    ARManager.shared.placePostIt(at: transform, model: model, isRemote: true)
//                    
//                case .polaroid(_):
//                    print("📸 [Multipeer] 폴라로이드 도착!")
//                    break
//                }
//            }
//        } catch {
//            // 잔여 데이터 패킷 무시 (로그 도배 방지)
//        }
//    }
    
    // 💡 [차이점 3] 연결 상태를 모니터링하기 위해 로그를 부활시켰습니다. (가장 중요)
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            switch state {
            case .connected:
                print("🔗 [Multipeer] \(peerID.displayName)님과 완벽하게 연결되었습니다!")
            case .connecting:
                print("⏳ [Multipeer] \(peerID.displayName)님과 연결을 시도 중입니다...")
            case .notConnected:
                print("❌ [Multipeer] \(peerID.displayName)님과 연결이 끊어졌습니다.")
            @unknown default:
                break
            }
        }
    }
    
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        invitationHandler(true, self.session)
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 10)
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}
