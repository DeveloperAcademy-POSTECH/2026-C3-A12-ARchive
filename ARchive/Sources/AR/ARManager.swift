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
    
    // 화면 좌표(2D)를 받아 3D 공간에 포스트잇을 붙이는 함수
//    func placePostIt(at screenPoint: CGPoint) {
//        guard let arView = arView else { return }
//
//        // 화면의 터치 좌표에서 3D 공간으로 레이저를 쏴서 평면을 찾음 (Raycast)
//        let results = arView.raycast(from: screenPoint, allowing: .estimatedPlane, alignment: .any)
//
//        // 레이저가 벽이나 바닥에 부딪혔다면
//        if let firstResult = results.first {
//            // 부딪힌 곳의 현실 3D 좌표
//            let worldTransform = firstResult.worldTransform
//
//            let stickyNote = StickyNoteEntity()
//
//            let anchor = AnchorEntity(world: worldTransform)
//            anchor.addChild(stickyNote)
//            arView.scene.addAnchor(anchor)
//
//            let generator = UIImpactFeedbackGenerator(style: .medium)
//            generator.impactOccurred()
//        } else {
//            print("실패: 평면을 찾지 못함")
//        }
//    }
}
