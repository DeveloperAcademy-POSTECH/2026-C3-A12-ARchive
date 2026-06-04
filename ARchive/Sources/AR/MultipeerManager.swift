//
//  MultipeerManager.swift
//  ARchive
//
//  Created by DS on 6/4/26.
//

// MultipeerManager.swift
import Foundation
import MultipeerConnectivity
import SwiftUI
internal import Combine
internal import ARKit

class MultipeerManager: NSObject, ObservableObject {
    static let shared = MultipeerManager()
    
    // 💡 중요: Info.plist의 Bonjour services 명단에 적은 고유 채널명과 완벽히 일치해야 합니다.
    private let serviceType = "archive-ar"
    private let myPeerID = MCPeerID(displayName: UIDevice.current.name)
    
    @Published var session: MCSession
    @Published var connectedPeers: [MCPeerID] = []
    
    // 동료들의 피어 ID와 AR 세션 고유 ID를 매핑해둘 명찰 바구니
    var peerSessionIDs = [MCPeerID: String]()
    
    private var serviceAdvertiser: MCNearbyServiceAdvertiser?
    private var serviceBrowser: MCNearbyServiceBrowser?
    
    private override init() {
        self.session = MCSession(peer: myPeerID, securityIdentity: nil, encryptionPreference: .required)
        super.init()
        self.session.delegate = self
        setupNetworking()
    }
    
    private func setupNetworking() {
        serviceAdvertiser = MCNearbyServiceAdvertiser(peer: myPeerID, discoveryInfo: nil, serviceType: serviceType)
        serviceAdvertiser?.delegate = self
        serviceAdvertiser?.startAdvertisingPeer()
        print("🛰️ [멀티피어] 나 여기있다고 사방에 광고판 가동 시작 (Advertiser ON)")
        
        serviceBrowser = MCNearbyServiceBrowser(peer: myPeerID, serviceType: serviceType)
        serviceBrowser?.delegate = self
        serviceBrowser?.startBrowsingForPeers()
        print("🎯 [멀티피어] 주변에 레이더 신호 쏘는 동료 기기 탐색 시작 (Browser ON)")
    }
    
    // 내 AR 세션의 주민등록번호(ID)를 주변 동료들에게 동보하는 함수
    func sendARSessionID() {
        guard let sessionID = ARManager.shared.getMySessionIDString() else { return }
        let commandString = "SessionID:\(sessionID)"
        if let data = commandString.data(using: .utf8) {
            sendToAllPeers(data, reliably: true) // ID는 소중하므로 안전한 TCP 모드 전송
        }
    }
    
    func sendToAllPeers(_ data: Data, reliably: Bool) {
        guard !session.connectedPeers.isEmpty else { return }
        do {
            try session.send(data, toPeers: session.connectedPeers, with: reliably ? .reliable : .unreliable)
        } catch {
            print("❌ [멀티피어] 데이터 전송 실패: \(error.localizedDescription)")
        }
    }
}

// MARK: - 🤝 MCSessionDelegate (실시간 수신 및 상태 관리소)
extension MultipeerManager: MCSessionDelegate {
    func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        // 분기 1: 문자열 데이터(세션 ID 명찰)가 날아온 경우
        if let commandString = String(data: data, encoding: .utf8), commandString.starts(with: "SessionID:") {
            let newSessionID = String(commandString.dropFirst("SessionID:".count))
            peerSessionIDs[peerID] = newSessionID
            print("🆔 [멀티피어 수신] 동료 [\(peerID.displayName)]의 AR 세션 ID 갱신 완료: \(newSessionID)")
            return
        }
        
        // 분기 2: 고빈도 3D 공간 지도 데이터 조각이 날아온 경우
        ARManager.shared.receiveCollaborationData(data)
    }
    
    func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        DispatchQueue.main.async {
            self.connectedPeers = session.connectedPeers
            switch state {
            case .connected:
                print("🔗 [멀티피어 상태] 연결 성공 ➡️ [\(peerID.displayName)]와 통신 다리 건설 완료!")
                // 완전히 붙은 순간 상호 세션 ID 악수 진행
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.sendARSessionID()
                }
            case .connecting:
                print("⏳ [멀티피어 상태] 연결 중... ➡️ [\(peerID.displayName)]와 주파수 맞추는 중")
            case .notConnected:
                print("❌ [멀티피어 상태] 연결 끊김 ➡️ [\(peerID.displayName)]가 망을 이탈함")
                if let sessionID = self.peerSessionIDs[peerID] {
                    ARManager.shared.removeAnchors(for: sessionID)
                    self.peerSessionIDs.removeValue(forKey: peerID)
                }
            @unknown default: break
            }
        }
    }
    
    func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String, fromPeer peerID: MCPeerID) {}
    func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, with progress: Progress) {}
    func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String, fromPeer peerID: MCPeerID, at localURL: URL?, withError error: Error?) {}
}

// MARK: - 📢 발견 및 초대 관리소
extension MultipeerManager: MCNearbyServiceAdvertiserDelegate {
    func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID, withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        print("📨 [멀티피어] [\(peerID.displayName)]에게 방 합치자는 초대장 수신 ➡️ 하이패스 자동 수락!")
        invitationHandler(true, self.session)
    }
}

extension MultipeerManager: MCNearbyServiceBrowserDelegate {
    func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID, withDiscoveryInfo info: [String : String]?) {
        print("🎯 [멀티피어] 주변 레이더망에 동료 [\(peerID.displayName)] 포착! ➡️ 즉시 초대장 발송")
        browser.invitePeer(peerID, to: self.session, withContext: nil, timeout: 10)
    }
    func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {}
}
