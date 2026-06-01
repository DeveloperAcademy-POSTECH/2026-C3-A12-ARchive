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
        // 가로 10cm, 세로 10cm, 두께 1mm
        let mesh = MeshResource.generateBox(width: 0.1, height: 0.1, depth: 0.001, cornerRadius: 0.002)
        let material = SimpleMaterial(color: .systemYellow, isMetallic: false)
        self.model = ModelComponent(mesh: mesh, materials: [material])
        
        self.transform.rotation = simd_quatf(angle: -.pi / 2, axis: [1, 0, 0])
    }
}
