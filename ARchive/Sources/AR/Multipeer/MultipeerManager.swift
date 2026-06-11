// MultipeerManager.swift
import MultipeerConnectivity
import ARKit
import UIKit

final class MultipeerManager: NSObject, MCSessionDelegate, MCNearbyServiceAdvertiserDelegate, MCNearbyServiceBrowserDelegate {
    
    typealias ConnectionStateHandler = (MultipeerConnectionStatus, Int) -> Void
    
    static let shared = MultipeerManager()
    private var lastEmptyPeerLogTime: Date = Date.distantPast
    private var lastCollaborationSendTime: TimeInterval = 0
    private let collaborationSendInterval: TimeInterval = 1.0 / 20.0
    private let sendQueue = DispatchQueue(label: "com.archive.multipeer.send")
    private var nearbyPeerIDs = Set<MCPeerID>()
    private var connectingPeerIDs = Set<MCPeerID>()
    private var connectionStateHandlers: [UUID: ConnectionStateHandler] = [:]
    private let serviceType = "ar-collab"
    private let myPeerId = MCPeerID(displayName: UIDevice.current.name)
    
    var session: MCSession!
    private var advertiser: MCNearbyServiceAdvertiser!
    private var browser: MCNearbyServiceBrowser!
    var connectionStatus: MultipeerConnectionStatus = .unavailable
    var connectedPeerCount: Int = 0
    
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
    @discardableResult
    func observeConnectionState(_ handler: @escaping ConnectionStateHandler) -> UUID {
        let id = UUID()
        connectionStateHandlers[id] = handler
        handler(connectionStatus, connectedPeerCount)
        return id
    }
    
    func removeConnectionStateObserver(_ id: UUID) {
        connectionStateHandlers.removeValue(forKey: id)
    }
    
    func sendCollaborationData(_ collaborationData: ARSession.CollaborationData) {
        let isCritical = collaborationData.priority == .critical
        
        sendQueue.async { [weak self] in
            guard let self else { return }
            let now = CACurrentMediaTime()
            
            if !isCritical {
                guard now - self.lastCollaborationSendTime >= self.collaborationSendInterval else { return }
                self.lastCollaborationSendTime = now
            }
            
            guard let encodedData = try? NSKeyedArchiver.archivedData(withRootObject: collaborationData, requiringSecureCoding: true) else { return }
            self.sendData(encodedData, reliably: isCritical)
        }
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
    
    // 갤러리 사진을 압축해서 데이터로 쏘는 전용 함수
    func sendImage(_ image: UIImage, withID imageID: String) {
        sendQueue.async { [weak self] in
            guard let self,
                  let imageData = image.jpegData(compressionQuality: 0.4) else { return }
            
            let payload = ImagePayload(imageID: imageID, imageData: imageData)
            guard let encoded = try? JSONEncoder().encode(payload) else { return }
            
            var packet = Data("IMAGE:".utf8)
            packet.append(encoded)
            
            self.sendData(packet, reliably: true)
            print("📤 [Multipeer] 갤러리 사진 배송 시작! (ID: \(imageID), 용량: \(imageData.count) bytes)")
        }
    }
    
    //  MCSessionDelegate (수신 로직)
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {            
            // 📸 1. 사진 데이터 처리
            if data.starts(with: "IMAGE:".utf8) {
                let payloadData = Data(data.dropFirst(6))
                if let payload = try? JSONDecoder().decode(ImagePayload.self, from: payloadData),
                   let image = UIImage(data: payload.imageData) {
                    DispatchQueue.main.async {
                        ImageSyncManager.shared.receiveSharedImage(image, withID: payload.imageID)
                    }
                }
                return // 사진 처리가 끝났으므로 여기서 함수를 강제 종료(탈출)
            }
            
        if data.count > 50000 {
            print("📥 [Multipeer] \(peerID.displayName)님으로부터 대형 데이터 수신 완료! (크기: \(data.count) bytes)")
        }
            
            do {
                if let collaborationData = try NSKeyedUnarchiver.unarchivedObject(ofClass: ARSession.CollaborationData.self, from: data) {
                    DispatchQueue.main.async {
                        ARCollaborationSyncController.shared.receive(collaborationData)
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
                self.connectingPeerIDs.remove(peerID)
                self.connectedPeerCount = session.connectedPeers.count
                self.updateConnectionStatus()
                print("🔗 [Multipeer] \(peerID.displayName)님과 완벽하게 연결되었습니다!")
            case .connecting:
                self.connectingPeerIDs.insert(peerID)
                self.updateConnectionStatus()
                print("⏳ [Multipeer] \(peerID.displayName)님과 연결을 시도 중입니다...")
            case .notConnected:
                self.connectingPeerIDs.remove(peerID)
                self.connectedPeerCount = session.connectedPeers.count
                self.updateConnectionStatus()
                print("❌ [Multipeer] \(peerID.displayName)님과 연결이 끊어졌습니다.")
                self.advertiser.startAdvertisingPeer()
                self.browser.startBrowsingForPeers()
            @unknown default: break
            }
        }
    }
    
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) { invitationHandler(true, self.session) }
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        DispatchQueue.main.async {
            self.nearbyPeerIDs.insert(peerID)
            self.updateConnectionStatus()
        }
        browser.invitePeer(peerID, to: session, withContext: nil, timeout: 10)
    }
    
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {
        DispatchQueue.main.async {
            self.nearbyPeerIDs.remove(peerID)
            self.connectingPeerIDs.remove(peerID)
            self.updateConnectionStatus()
        }
    }
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
    
    private func updateConnectionStatus() {
        if connectedPeerCount > 0 {
            connectionStatus = .connected
        } else if !connectingPeerIDs.isEmpty || !nearbyPeerIDs.isEmpty {
            connectionStatus = .searching
        } else {
            connectionStatus = .unavailable
        }
        
        notifyConnectionStateChanged()
    }
    
    private func notifyConnectionStateChanged() {
        connectionStateHandlers.values.forEach { handler in
            handler(connectionStatus, connectedPeerCount)
        }
    }
}
