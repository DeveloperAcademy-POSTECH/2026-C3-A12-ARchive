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

class ARManager {
    static let shared = ARManager()
    weak var arView: ARView?
    
    func getTransform(at screenPoint: CGPoint) -> simd_float4x4? {
        guard let arView = arView else { return nil }
        let results = arView.raycast(from: screenPoint, allowing: .estimatedPlane, alignment: .any)
        
        return results.first?.worldTransform
    }
    
    // 3D 월드 좌표(simd_float4x4)를 직접 받아서 포스트잇을 붙임
    func placePostIt(at transform: simd_float4x4) {
        guard let arView = arView else { return }
        
        let stickyNote = StickyNoteEntity()
        
        stickyNote.position = [0, 0.005, 0]
        let anchor = AnchorEntity(world: transform)
        anchor.addChild(stickyNote)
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
}
