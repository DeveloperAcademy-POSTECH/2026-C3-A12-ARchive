//
//  PlacedItem.swift
//  ARchive
//
//  Created by 카린 on 6/10/26.
//

import RealityKit
import Foundation
import simd

final class PlacedItem {
    let anchorID: UUID                  // 이 항목의 식별자 (포스트잇/폴라로이드 공통)
    let transform: simd_float4x4        // 배치된 위치
    var isReady = false                 // 5초를 채웠는지
    var isGrouped = false               // 그룹에 묶였는지
    private var timer: Timer?

    init(anchorID: UUID, transform: simd_float4x4) {
        self.anchorID = anchorID
        self.transform = transform
        startTimer()                    // 생성되자마자 5초 타이머 시작
    }

    // 위치 (x, y, z)
    var worldPosition: SIMD3<Float> {
        let p = transform.columns.3
        return SIMD3<Float>(p.x, p.y, p.z)
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 8, repeats: false) { [weak self] _ in
            guard let self = self else { return }
            self.isReady = true
            print("⏰ 8초 경과 - isReady=true")
            ARManager.shared.checkAllReady()   // 8초 채움 → 관리자에 보고
        }
    }
    
    func restartTimer() {
        isReady = false      // 아직 8초 안 됨 상태로 되돌리기
        startTimer()         // 8초 타이머 다시 시작
    }
}
