//
//  ARManager.swift
//  ARchive
//
//  Created by 김나영 on 6/1/26.
//


import RealityKit
import ARKit
import UIKit

class ARManager {
    // 앱 어디서든 접근할 수 있는 싱글톤 인스턴스
    static let shared = ARManager()
    
    weak var arView: ARView?
    
    // 화면 좌표(2D)를 받아 3D 공간에 포스트잇을 붙이는 함수
    func placePostIt(at screenPoint: CGPoint) {
        guard let arView = arView else { return }
        
        // 1. Raycast (레이저 쏘기)
        // 화면의 터치 좌표에서 3D 공간으로 레이저를 쏴서 평면을 찾음
        let results = arView.raycast(from: screenPoint, allowing: .estimatedPlane, alignment: .any)
        
        // 2. 레이저가 벽이나 바닥에 부딪혔다면
        if let firstResult = results.first {
            // 부딪힌 곳의 현실 3D 좌표
            let worldTransform = firstResult.worldTransform
            
            let stickyNote = StickyNoteEntity()
            
            let anchor = AnchorEntity(world: worldTransform)
            anchor.addChild(stickyNote)
            arView.scene.addAnchor(anchor)
            
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        } else {
            print("실패: 평면을 찾지 못함")
        }
    }
}
