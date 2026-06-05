// MultipeerManager.swift
import MultipeerConnectivity
import ARKit
import SwiftUI
internal import Combine

@Observable
class MultipeerManager: NSObject, MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate {
    
    static let shared = MultipeerManager()
    private var lastEmptyPeerLogTime: Date = Date.distantPast
    private let serviceType = "ar-collab"
    private let myPeerId = MCPeerID(displayName: UIDevice.current.name)
    
    var session: MCSession!
    private var advertiser: MCNearbyServiceAdvertiser!
    private var browser: MCNearbyServiceBrowser!
    
    var connectedPeers: [MCPeerID] { session.connectedPeers }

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
            // 크리티컬 데이터 전송이나 대형 지도 패킷 전송 시에만 로그 출력하여 버퍼 모니터링
            if reliably || data.count > 50000 {
                print("✅ [Multipeer] 공간 지도 데이터 전송 완료! (크기: \(data.count) bytes, 모드: \(reliably ? "TCP" : "UDP")")
            }
        } catch {
            print("❌ [Multipeer] 데이터 전송 실패: \(error.localizedDescription)")
        }
    }
    
    // MARK: - MCSessionDelegate
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        // 오직 ARKit '공간 지도(CollaborationData)' 수신 및 주입만 처리합니다.
        if let collaborationData = try? NSKeyedUnarchiver.unarchivedObject(ofClass: ARSession.CollaborationData.self, from: data) {
            
            if collaborationData.priority == .critical || data.count > 50000 {
                print("🧱 [Multipeer] 🚨 중요 공간 지도 수신 성공! (크기: \(data.count) bytes)")
            }
            
            DispatchQueue.main.async {
                ARManager.shared.receiveCollaborationData(collaborationData)
            }
        }
    }
    
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            switch state {
            case .connected:
                print("🔗 [Multipeer] \(peerID.displayName)님과 완벽하게 연결되었습니다!")
            case .connecting:
                print("⏳ [Multipeer] \(peerID.displayName)님과 연결을 시도 중입니다...")
            case .notConnected:
                print("❌ [Multipeer] \(peerID.displayName)님과 연결이 끊어졌습니다.")
            @unknown default: break
            }
        }
    }
    
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) { invitationHandler(true, self.session) }
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) { browser.invitePeer(peerID, to: session, withContext: nil, timeout: 10) }
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}
