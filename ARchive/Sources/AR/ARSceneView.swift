//
//  ARSceneView.swift
//  ARchive
//
//  Created by 김나영 on 5/29/26.
//

import SwiftUI
import RealityKit
import ARKit

// MARK: - 1. 메인 시작 화면
//뷰 두개로 나뉨
struct ARSceneView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                NavigationLink("Mesh ON") {
                    ARMeshView(showMesh: true)
                }
                .buttonStyle(.borderedProminent)
                
                NavigationLink("Mesh OFF") {
                    ARMeshView(showMesh: false)
                }
                .buttonStyle(.bordered)
            }
            .padding()
            .navigationTitle("AR test")
        }
    }
}

//바로 meshview로 진입
/*
struct ContentView: View {
    var body: some View {
        ARMeshView(showMesh: true)
            .ignoresSafeArea()
    }
}
 */



// MARK: - 2. AR 화면을 보여주는 뷰
struct ARMeshView: View {
    let showMesh: Bool
    
    var body: some View {
        ARViewContainer(isMeshVisible: showMesh)
            .ignoresSafeArea()
            .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - 3. RealityKit과 ARKit을 연결하는 틀 (LiDAR 전용)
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
        runARSession(on: arView, meshVisible: isMeshVisible)
        setupCoachingOverlay(for: arView, context: context)
        return arView
    }
    
    func updateUIView(_ arView: ARView, context: Context) {
        runARSession(on: arView, meshVisible: isMeshVisible)
    }
    
    private func runARSession(on arView: ARView, meshVisible: Bool) {
        let configuration = ARWorldTrackingConfiguration()
        
        // 바닥과 벽면 평면 감지 활성화
        configuration.planeDetection = [.horizontal, .vertical]
        
        // Pro 기기용 Scene Reconstruction 및 디버그 옵션 적용 (LiDAR)
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            configuration.sceneReconstruction = .mesh
            
            if meshVisible {
                arView.debugOptions.insert(.showSceneUnderstanding)
            } else {
                arView.debugOptions.remove(.showSceneUnderstanding)
            }
        }
        
        let runOptions: ARSession.RunOptions = [.resetTracking, .removeExistingAnchors]
        arView.session.run(configuration, options: runOptions)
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
        coachingOverlay.setActive(true, animated: true)
    }
}


#Preview {
    ARSceneView()
}
