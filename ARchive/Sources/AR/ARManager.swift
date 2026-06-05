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
    
    var renderedAnchorIDs = Set<UUID>() //추가
    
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
//        let anchor = AnchorEntity(world: transform)
//        anchor.addChild(postItEntity)
//        arView.scene.addAnchor(anchor)
//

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
            
            // 💡 [개선] 무거운 JSON 인코딩 대신, 파이프(|) 기호로 단순하게 이어 붙입니다.
            // 결과물: "postit|안녕하세요|DS|yellow"
            let anchorName = "postit|\(model.text)|\(model.authorName)|\(model.colorName)"
            
            let arAnchor = ARAnchor(name: anchorName, transform: transform)
            arView.session.add(anchor: arAnchor)
            
            // 내 화면 즉시 렌더링 (0초 딜레이)
            if let postItEntity = AREntityFactory.createPostItEntity(from: model) {
                postItEntity.position = [0, 0.005, 0]
                let anchorEntity = AnchorEntity(anchor: arAnchor)
                anchorEntity.addChild(postItEntity)
                arView.scene.addAnchor(anchorEntity)
            }
            
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        }
    // 폴라로이드 부착 함수
//    func placePolaroid(at transform: simd_float4x4, model: PolaroidModel) {
//        guard let arView = arView else { return }
//        
//        guard let polaroidEntity = AREntityFactory.createPolaroidEntity(from: model) else { return }
//        
//        polaroidEntity.position = [0, 0.005, 0]
//        
//        let anchor = AnchorEntity(world: transform)
//        anchor.addChild(polaroidEntity)
//        arView.scene.addAnchor(anchor)
//        
//        let generator = UIImpactFeedbackGenerator(style: .medium)
//        generator.impactOccurred()
//    }
    func placePolaroid(at transform: simd_float4x4, model: PolaroidModel) {
            guard let arView = arView else { return }
            
            // 💡 1. 무거운 JSON 대신 파이프(|) 기호로 초압축 이름표 생성
            // 결과: "polaroid|이미지이름|작성자"
            let anchorName = "polaroid|\(model.text)|\(model.authorName)"
            
            // 2. ARKit 고속도로(세션)에 앵커 등록 -> 상대방에게 0.01초 만에 전송됨
            let arAnchor = ARAnchor(name: anchorName, transform: transform)
            arView.session.add(anchor: arAnchor)
            
            // 3. UX 최적화: 델리게이트 기다리지 않고 내 화면에 0초 만에 즉시 렌더링
            if let polaroidEntity = AREntityFactory.createPolaroidEntity(from: model) {
                polaroidEntity.position = [0, 0.005, 0]
                
                // 💡 중요: 맨땅이 아니라 방금 만든 Native 앵커에 묶습니다.
                let anchorEntity = AnchorEntity(anchor: arAnchor)
                anchorEntity.addChild(polaroidEntity)
                arView.scene.addAnchor(anchorEntity)
            }
            
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
            
            print("📸 [ARManager] 내 화면 즉시 배치 및 하이브리드 앵커 전송 완료: \(anchorName)")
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
