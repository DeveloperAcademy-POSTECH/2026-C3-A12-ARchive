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
class ARManager {
    static let shared = ARManager()
    weak var arView: ARView?
    
    func getTransform(at screenPoint: CGPoint) -> simd_float4x4? {
        guard let arView = arView else { return nil }
        let results = arView.raycast(from: screenPoint, allowing: .estimatedPlane, alignment: .any)
        
        return results.first?.worldTransform
    }
    
    // 포스트잇 부착 함수
    func placePostIt(at transform: simd_float4x4, model: PostItModel) -> UUID? {
        guard let arView = arView else { return nil}
        
        guard let postItEntity = AREntityFactory.createPostItEntity(from: model) else { return nil }
        
        postItEntity.position = [0, 0.005, 0]
        
        let anchor = AnchorEntity(world: transform)
        anchor.addChild(postItEntity)
        arView.scene.addAnchor(anchor)
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        let arAnchor = ARAnchor(transform: transform)
        arView.session.add(anchor: arAnchor)
        
        return arAnchor.identifier
    }
    
    // 폴라로이드 부착 함수
    func placePolaroid(at transform: simd_float4x4, model: PolaroidModel) -> UUID?{
        guard let arView = arView else { return nil }
        
        guard let polaroidEntity = AREntityFactory.createPolaroidEntity(from: model) else { return nil}
        
        polaroidEntity.position = [0, 0.005, 0]
        
        let anchor = AnchorEntity(world: transform)
        anchor.addChild(polaroidEntity)
        arView.scene.addAnchor(anchor)
        
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
        
        let arAnchor = ARAnchor(transform: transform)
        arView.session.add(anchor: arAnchor)
        
        return arAnchor.identifier
        
    }
    
    func pauseSession() {
        arView?.session.pause()
    }
    
    func resumeSession() {
        guard let arView = arView, let configuration = arView.session.configuration else { return }
        
        arView.session.run(configuration)
    }
}
