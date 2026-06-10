//
//  File.swift
//  ARchive
//
//  Created by DS on 6/8/26.
//

import Foundation

// 앱의 진입 흐름을 정의하는 Enum
enum AppFlowState: Int {
    case onboarding = 0  // 1단계: 온보딩 슬라이드
    case login = 1       // 2단계: 애플 로그인
    case nickname = 2    // 3단계: 닉네임 설정
    case permissionGuide = 3 // 4단계: 권한 안내 가이드
    case main = 4        // 5단계: AR 메인 화면
}
