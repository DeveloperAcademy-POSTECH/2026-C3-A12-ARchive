// ARViewContainer.swift
import SwiftUI
import RealityKit
internal import ARKit

struct ARViewContainer: UIViewRepresentable {
    let isMeshVisible: Bool
    
    func makeUIView(context: Context) -> ARView {
        // 🔥 [매우 중요] 이미 캐싱된 엔진 인스턴스가 있다면 파괴하지 않고 그대로 복귀!
        // 이 처리가 되어야 SwiftUI 상태가 변해도 내 3D 좌표 세계관이 초기화되지 않습니다.
        if let existingView = ARManager.shared.arView {
            return existingView
        }

        let arView = ARView(frame: .zero)
        arView.automaticallyConfigureSession = false
        
        // 사령탑 매니저에게 실시간 데이터 중계 전권 위임
        arView.session.delegate = ARManager.shared
        ARManager.shared.setupSessionIDObservation(for: arView.session)
        
        ARManager.shared.arView = arView
        runARSession(on: arView)
        updateDebugOptions(on: arView)
        
        // ❌ 일반 기기의 공간 오차 파묻힘 현상 디버깅을 위해 차폐 옵션(occlusion)은 과감히 제외합니다.
        // arView.environment.sceneUnderstanding.options.insert(.occlusion)
        
        return arView
    }
    
    func updateUIView(_ arView: ARView, context: Context) {
        updateDebugOptions(on: arView)
    }
    
    private func runARSession(on arView: ARView) {
        let configuration = ARWorldTrackingConfiguration()
        
        // 🔥 멀티유저 협업 매칭 모듈 전격 가동 스위치 오픈!
            configuration.isCollaborationEnabled = true
        
        configuration.planeDetection = [.horizontal, .vertical]
        if ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh) {
            configuration.sceneReconstruction = .mesh
        }
        
        // 🚨 [수정] 부드러운 지도 조각 누적 병합을 위해 기존 세션을 강제 파괴하는 옵션([.resetTracking])은 지워버립니다.
        arView.session.run(configuration, options: [])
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
}
