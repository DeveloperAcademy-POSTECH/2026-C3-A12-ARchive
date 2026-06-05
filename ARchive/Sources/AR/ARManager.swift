//
//  ARManager.swift
//  ARchive
//
//  Created by 김나영 on 6/1/26.
//


import RealityKit
import ARKit
import UIKit
import simd

@MainActor
class ARManager: NSObject, ARSessionDelegate { // multipeer 기술을 위해 NSObject 채택
    static let shared = ARManager()
    weak var arView: ARView?
    
    func getTransform(at screenPoint: CGPoint) -> simd_float4x4? {
        guard let arView = arView else { return nil }
        let results = arView.raycast(from: screenPoint, allowing: .estimatedPlane, alignment: .any)
        
        return results.first?.worldTransform
    }
    
    // 포스트잇 부착 함수
//    func placePostIt(at transform: simd_float4x4, model: PostItModel, isRemote: Bool = false) { //multipeer 기술을 위해 isRemote 추가
//        guard let arView = arView else { return }
//        
//        let arAnchor = ARAnchor(transform: transform)
//            arView.session.add(anchor: arAnchor) //multipeer 기술을 위해
//        
//        guard let postItEntity = AREntityFactory.createPostItEntity(from: model) else { return }
//        
//        postItEntity.position = [0, 0.005, 0]
//        
//        //기존 코드 by Nana
////        let anchor = AnchorEntity(world: transform)
////        anchor.addChild(postItEntity)
////        arView.scene.addAnchor(anchor)
//         
//        //수정 코드 by Kevin
//        let anchorEntity = AnchorEntity(anchor: arAnchor)
//            anchorEntity.addChild(postItEntity)
//            arView.scene.addAnchor(anchorEntity)
//        //여기까지
//        
//        let generator = UIImpactFeedbackGenerator(style: .medium)
//        generator.impactOccurred()
//        
//        // if문 추가
//        if !isRemote {
//                let sharedData = SharedPostIt(
//                    id: UUID(),
//                    text: model.text,
//                    authorName: model.authorName,
//                    colorName: model.colorName,
//                    transform: transform.toFloatArray // 행렬을 배열로 변환해서 전송
//                )
//                
//                let message = NetworkMessage.postIt(sharedData)
//                if let encoded = try? JSONEncoder().encode(message) {
//                    MultipeerManager.shared.sendData(encoded)
//                }
//            }
//    }
    func placePostIt(at transform: simd_float4x4, model: PostItModel) {
        guard let arView = arView else { return }
        
        // 1. NetworkModels에 있는 CompactPostIt 사용
        let compactData = CompactPostIt(t: model.text, a: model.authorName, c: model.colorName)
        guard let jsonData = try? JSONEncoder().encode(compactData),
              let jsonString = String(data: jsonData, encoding: .utf8) else { return }
        
        // 2. 앵커 이름표에 "postit_" 이라는 암호와 함께 JSON을 달아줍니다.
        let anchorName = "postit_" + jsonString
        
        // 3. ARKit 엔진에 앵커를 등록합니다!
        let arAnchor = ARAnchor(name: anchorName, transform: transform)
        arView.session.add(anchor: arAnchor)
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        print("👇 [ARManager] 하이브리드 앵커 등록 완료: \(anchorName)")
    }
    // 폴라로이드 부착 함수
    func placePolaroid(at transform: simd_float4x4, model: PolaroidModel) {
        guard let arView = arView else { return }
        
        guard let polaroidEntity = AREntityFactory.createPolaroidEntity(from: model) else { return }
        
        polaroidEntity.position = [0, 0.005, 0]
        
        let anchor = AnchorEntity(world: transform)
        anchor.addChild(polaroidEntity)
        arView.scene.addAnchor(anchor)
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }
    
    func pauseSession() {
        arView?.session.pause()
    }
    
    func resumeSession() {
        guard let arView = arView, let configuration = arView.session.configuration else { return }
        
        arView.session.run(configuration)
    }
    func setupSessionDelegate(for arView: ARView) {
            arView.session.delegate = self
    }
}
