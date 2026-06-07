import Foundation
import UIKit
import RealityKit
import ARKit

class ImageSyncManager {
    static let shared = ImageSyncManager()
    
    var imageCache: [String: UIImage] = [:]
    var pendingPolaroidAnchors: [String: ARAnchor] = [:]
    
    private init() {}
    
    func receiveSharedImage(_ image: UIImage, withID imageID: String) {
        imageCache[imageID] = image
        
        // 대기소에 앵커가 있는지 확인
        if let pendingAnchor = pendingPolaroidAnchors[imageID] {
            let parts = pendingAnchor.name!.components(separatedBy: "|")
            let author = parts.count >= 3 ? parts[2] : "Unknown"
            let textContent = parts.count >= 4 ? parts[3] : "" // 💡 텍스트 조각을 꺼냅니다!
            let dateContent = parts.count >= 5 ? parts[4] : ""
            
            // 💡 기존의 text: "" 부분을 textContent로 바꿔줍니다!
            let model = PolaroidModel(text: textContent, authorName: author, dateString: dateContent, image: image)
            
            if let polaroidEntity = AREntityFactory.createPolaroidEntity(from: model) {
                polaroidEntity.position = [0, 0.005, 0]
                let anchorEntity = AnchorEntity(anchor: pendingAnchor)
                anchorEntity.addChild(polaroidEntity)
                
                if let arView = ARManager.shared.arView {
                    arView.scene.addAnchor(anchorEntity)
                    print("✅ [성공] 대기하던 앵커에 사진과 텍스트가 모두 붙었습니다.")
                }
            }
            pendingPolaroidAnchors.removeValue(forKey: imageID)
        }
    }
}
