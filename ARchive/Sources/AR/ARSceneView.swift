//
//  ARSceneView.swift
//  ARchive
//
//  Created by 김나영 on 5/29/26.
//

import SwiftUI
import RealityKit
import ARKit

// MARK: 메인 시작 화면
struct ARSceneView: View {
    @State private var showMesh: Bool = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            ARViewContainer(isMeshVisible: showMesh)
                .ignoresSafeArea()
            
            Button(action: {
                showMesh.toggle()
            }) {
                Text(showMesh ? "Mesh OFF" : "Mesh ON")
                    .font(.headline)
                    .padding()
                    .frame(width: 140)
                    .background(showMesh ? Color.red.opacity(0.8) : Color.blue.opacity(0.8))
                    .foregroundColor(.white)
                    .cornerRadius(20)
                    .shadow(radius: 5)
            }
            .padding(.bottom, 40)
        }
    }
}

// MARK: AR 화면을 보여주는 뷰
struct ARMeshView: View {
    let showMesh: Bool
    
    var body: some View {
        ARViewContainer(isMeshVisible: showMesh)
            .ignoresSafeArea()
            .navigationBarTitleDisplayMode(.inline)
    }
}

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
        runARSession(on: arView)
        updateDebugOptions(on: arView)
        
        setupCoachingOverlay(for: arView, context: context)
        return arView
    }
    
    func updateUIView(_ arView: ARView, context: Context) {
        updateDebugOptions(on: arView)
    }
    
    private func runARSession(on arView: ARView) {
        let configuration = ARWorldTrackingConfiguration()
        
        // 바닥과 벽면 평면 감지 활성화
        configuration.planeDetection = [.horizontal, .vertical]
        
        // Pro 기기용 Scene Reconstruction 및 디버그 옵션 적용 (LiDAR)
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            configuration.sceneReconstruction = .mesh
        }
        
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
        
        // TODO: 빼야함..?ㅜ
        coachingOverlay.setActive(true, animated: true)
    }
}


#Preview {
    ARSceneView()
}
