//
//  ARView+Coaching.swift
//  ARchive
//
//  Created by 김나영 on 5/31/26.
//

import Foundation
import ARKit
import RealityKit
import UIKit

extension ARView: ARCoachingOverlayViewDelegate {
    func setupCoachingOverlay() {
        let coachingOverlay = ARCoachingOverlayView()
        
        coachingOverlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        
        // TODO: 어떤 걸 인식할 때까지 코칭뷰를 띄워야할까?
        // [.anyPlane, .tracking, .horizontalPlane, .verticalPlane, .geoTracking]
        coachingOverlay.goal = .anyPlane
        coachingOverlay.session = self.session
        
        self.addSubview(coachingOverlay)
    }
    
    public func coachingOverlayViewDidDeactivate(_ coachingOverlayView: ARCoachingOverlayView) {
        print("공간 인식 완료, 코칭 뷰 종료.")
        // TODO: 나중에 여기에 "이제 포스트잇을 붙여보세요" 같은 토스트 메시지를 띄우면 좋을 듯.
    }
}
