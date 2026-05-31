//
//  StickyNoteEntity.swift
//  ARchive
//
//  Created by 김나영 on 5/31/26.
//


import RealityKit
import UIKit

class StickyNoteEntity: Entity, HasModel {
    
    required init() {
        super.init()
        self.setupModel()
    }
    
    private func setupModel() {
        // 1. 형태 (Mesh): 가로 10cm, 세로 10cm, 두께 1mm의 아주 얇은 판
        let mesh = MeshResource.generateBox(width: 0.1, height: 0.1, depth: 0.001, cornerRadius: 0.002)
        
        // 2. 색상 (Material): 빛을 반사하지 않는(isMetallic: false) 포스트잇 노란색
        let material = SimpleMaterial(color: .systemYellow, isMetallic: false)
        
        // 3. 엔티티에 조립
        self.model = ModelComponent(mesh: mesh, materials: [material])
    }
}
