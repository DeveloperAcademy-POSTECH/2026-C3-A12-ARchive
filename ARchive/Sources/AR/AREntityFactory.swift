//
//  AREntityFactory.swift
//  ARchive
//
//  Created by 김나영 on 6/5/26.
//


import Foundation
import RealityKit
import SwiftUI

// MARK: - SwiftUI 뷰를 3D Entity로 변환해주는 팩토리
enum AREntityFactory {
    
    // 포스트잇 3D 모델 생성
    @MainActor
    static func createPostItEntity(from model: PostItModel) -> ModelEntity? {
        // SwiftUI 뷰를 고정된 크기 300x300로 렌더링 준비
        let view = PostItComponent(postItModel: model, isCompact: false)
            .frame(width: 300, height: 300)
        
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2.0 // 레티나 디스플레이급 선명도를 위해 스케일 업
        
        guard let uiImage = renderer.uiImage,
              let cgImage = uiImage.cgImage else { return nil }
        
        // 이미지를 3D 텍스처로 변환
        do {
            let texture = try TextureResource(image: cgImage, options: .init(semantic: .color))
            var material = UnlitMaterial() // 주변 조명에 영향받지 않고 뷰 원본 색상 그대로 출력
            material.blending = .transparent(opacity: .init(scale: 1.0))
            material.color = .init(texture: .init(texture))
            
            // 10cm x 10cm 크기의 얇은 평면 생성
            let mesh = MeshResource.generatePlane(width: 0.1, depth: 0.1)
            let entity = ModelEntity(mesh: mesh, materials: [material])
            
            // 충돌 형체 자동 생성
            entity.generateCollisionShapes(recursive: true)
            
            return entity
        } catch {
            print("포스트잇 텍스처 생성 실패: \(error)")
            return nil
        }
    }
    
    // 폴라로이드 3D 모델 생성
    @MainActor
    static func createPolaroidEntity(from model: PolaroidModel) -> ModelEntity? {
        // 300x400으로 렌더링
        let view = PolaroidComponent(polaroidModel: model, isCompact: false)
            .frame(width: 300, height: 400)
        
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2.0
        
        guard let uiImage = renderer.uiImage,
              let cgImage = uiImage.cgImage else { return nil }
        
        do {
            let texture = try TextureResource(image: cgImage, options: .init(semantic: .color))
            var material = UnlitMaterial()
            material.blending = .transparent(opacity: .init(scale: 1.0))
            material.color = .init(texture: .init(texture))
            
            // 10cm x 13.3cm 크기의 평면 생성 (3:4 비율 유지)
            let mesh = MeshResource.generatePlane(width: 0.1, depth: 0.1333)
            let entity = ModelEntity(mesh: mesh, materials: [material])
            
            // 충돌 형체 자동 생성
            entity.generateCollisionShapes(recursive: true)
            
            return entity
        } catch {
            print("폴라로이드 텍스처 생성 실패: \(error)")
            return nil
        }
    }
}
