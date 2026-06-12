import Foundation
import Observation

@Observable
final class MultipeerViewModel {
    private let multipeerManager: MultipeerManager
    private var observerID: UUID?

    var connectionStatus: MultipeerConnectionStatus = .unavailable
    var connectedPeerCount: Int = 0

    init(multipeerManager: MultipeerManager = .shared) {
        self.multipeerManager = multipeerManager
        observerID = multipeerManager.observeConnectionState { [weak self] status, peerCount in
            self?.connectionStatus = status
            self?.connectedPeerCount = peerCount
        }
    }

    deinit {
        if let observerID {
            multipeerManager.removeConnectionStateObserver(observerID)
        }
    }
}
