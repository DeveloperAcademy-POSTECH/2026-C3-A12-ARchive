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
    
    // MARK: - 🚀 전송 로직 (공간 지도 & 사진)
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
    
    // 갤러리 사진을 압축해서 데이터로 쏘는 전용 함수
    func sendImage(_ image: UIImage, withID imageID: String) {
        guard let imageData = image.jpegData(compressionQuality: 0.4) else { return }
        
        let payload = ImagePayload(imageID: imageID, imageData: imageData)
        guard let encoded = try? JSONEncoder().encode(payload) else { return }
        
        var packet = Data("IMAGE:".utf8)
        packet.append(encoded)
        
        sendData(packet, reliably: true)
        print("📤 [Multipeer] 갤러리 사진 배송 시작! (ID: \(imageID), 용량: \(imageData.count) bytes)")
    }
    
    // MARK: - 📥 MCSessionDelegate (수신 로직)
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {            
            // 📸 1. 사진 데이터 처리
            if data.starts(with: "IMAGE:".utf8) {
                let payloadData = data.dropFirst(6)
                if let payload = try? JSONDecoder().decode(ImagePayload.self, from: payloadData),
                   let image = UIImage(data: payload.imageData) {
                    DispatchQueue.main.async {
                        ImageSyncManager.shared.receiveSharedImage(image, withID: payload.imageID)
                    }
                }
                return // 💡 맞습니다! 사진 처리가 끝났으므로 여기서 함수를 강제 종료(탈출)합니다.
            }
            
        print("📥 [Multipeer] \(peerID.displayName)님으로부터 데이터 수신 완료! (크기: \(data.count) bytes)")
            
            do {
                // try? 대신 try를 써서 에러의 진짜 원인을 잡습니다.
                if let collaborationData = try NSKeyedUnarchiver.unarchivedObject(ofClass: ARSession.CollaborationData.self, from: data) {
                    print("✅ [Multipeer] 공간 지도 압축 해제 성공! AR 엔진에 주입합니다.")
                    DispatchQueue.main.async {
                        ARManager.shared.receiveCollaborationData(collaborationData)
                    }
                } else {
                    print("⚠️ [Multipeer] 압축은 풀렸지만 CollaborationData 포맷이 아닙니다.")
                }
            } catch {
                // 여기서 에러가 난다면 iOS 버전 문제이거나 데이터 찌끄러기 문제입니다.
                print("❌ [Multipeer] 공간 지도 압축 해제 실패: \(error.localizedDescription)")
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
                self.advertiser.startAdvertisingPeer()
                self.browser.startBrowsingForPeers()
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
