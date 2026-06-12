import ARKit

final class ARCollaborationSyncController {
    static let shared = ARCollaborationSyncController()

    private let multipeerManager: MultipeerManager

    private init(multipeerManager: MultipeerManager = .shared) {
        self.multipeerManager = multipeerManager
    }

    func send(_ collaborationData: ARSession.CollaborationData) {
        multipeerManager.sendCollaborationData(collaborationData)
    }

    func receive(_ collaborationData: ARSession.CollaborationData) {
        ARManager.shared.receiveCollaborationData(collaborationData)
    }
}
