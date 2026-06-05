//
//  ARViewContainer.swift
//  ARchive
//
//  Created by 김나영 on 5/31/26.
//

import SwiftUI
import RealityKit
import ARKit

// MARK: RealityKit과 ARKit을 연결하는 틀 (LiDAR 전용)
struct ARViewContainer: UIViewRepresentable {
    let isMeshVisible: Bool
    
    class Coordinator: NSObject, ARCoachingOverlayViewDelegate {
        func coachingOverlayViewDidDeactivate(_ coachingOverlayView: ARCoachingOverlayView) {
            print("공간 인식 완료 -> 코칭 뷰 종료")
        }
    }
    
    func makeCoordinator() -> Coordinator {
        return Coordinator()
    }
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        arView.automaticallyConfigureSession = false
        
        ARManager.shared.arView = arView
        runARSession(on: arView)
        updateDebugOptions(on: arView)
        setupCoachingOverlay(for: arView, context: context)
        
//        arView.environment.sceneUnderstanding.options.insert(.occlusion)
        
        return arView
    }
    
    func updateUIView(_ arView: ARView, context: Context) {
        updateDebugOptions(on: arView)
    }
    
    private func runARSession(on arView: ARView) {
        let configuration = ARWorldTrackingConfiguration()
        
        // 바닥과 벽면 평면 감지 활성화
        configuration.planeDetection = [.horizontal, .vertical]
        
        configuration.isCollaborationEnabled = true // multipeer 기술을 위해 추가r
        
        // Pro 기기용 Scene Reconstruction 및 디버그 옵션 적용 (LiDAR)
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            configuration.sceneReconstruction = .mesh
        }
        
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentationWithDepth) {
            // 지원 가능하면 깊이까지 정밀 인식
            configuration.frameSemantics.insert(.personSegmentationWithDepth)
        } else if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentation) {
            // 지원 안되면 일반 personSegmentation
            configuration.frameSemantics.insert(.personSegmentation)
        }
        
        arView.session.delegate = ARManager.shared // 💡 multipeer 기술을 위해 델리게이트 연결
        let runOptions: ARSession.RunOptions = [.resetTracking, .removeExistingAnchors]
        arView.session.run(configuration, options: runOptions)
    }
    
    private func updateDebugOptions(on arView: ARView) {
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            if isMeshVisible {
                arView.debugOptions.insert(.showSceneUnderstanding)
            } else {
                arView.debugOptions.remove(.showSceneUnderstanding)
            }
        }
    }
    
    private func setupCoachingOverlay(for arView: ARView, context: Context) {
        let coachingOverlay = ARCoachingOverlayView()
        
        coachingOverlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        // TODO: 어떤 걸 인식할 때까지 코칭뷰를 띄워야할까?
        // [.anyPlane, .tracking, .horizontalPlane, .verticalPlane, .geoTracking]
        coachingOverlay.goal = .anyPlane
        coachingOverlay.session = arView.session
        
        coachingOverlay.delegate = context.coordinator
        
        arView.addSubview(coachingOverlay)
        
        // MARK: 빼야함..?ㅜ
//        coachingOverlay.setActive(true, animated: true)
    }
}
