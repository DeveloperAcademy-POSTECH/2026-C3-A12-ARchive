//
//  ContainerView.swift
//  ARchive
//
//  Created by DS on 6/1/26.
//

import SwiftUI

// 💡 1. 앱의 진입 흐름을 정의하는 Enum 만들기 (숫자로 저장되도록 Int 채택)
enum AppFlowState: Int {
    case onboarding = 0  // 1단계: 온보딩 슬라이드
    case login = 1       // 2단계: 애플 로그인
    case nickname = 2    // 3단계: 닉네임 설정
    case permissionGuide = 3 // 4단계: 권한 안내 가이드
    case main = 4        // 5단계: AR 메인 화면
}

struct OnboardingContainerView: View {
    // 💡 2. 3개였던 Bool 변수를 단 '하나'의 숫자로 매핑해 보관! (기본값은 0번 온보딩)
    @AppStorage("appFlowState") var currentFlow: AppFlowState = .onboarding
    
    var body: some View {
        ZStack {
            // 💡 3. switch문을 쓰면 오타 없이 완벽하게 분기 처리가 가능합니다.
            switch currentFlow {
            case .onboarding:
                // 💡 다음 단계로 넘길 때 리모컨으로 .login을 찔러 넣어줍니다.
                OnboardingView(currentFlow: $currentFlow)
                
            case .login:
                LoginView(currentFlow: $currentFlow)
                
            case .nickname:
                NicknameSetupView(currentFlow: $currentFlow)
                
            case .permissionGuide:
                PermissionGuideView(hasSeenGuide: Binding(
                    get: { currentFlow == .main },
                    set: { isSeen in
                        if isSeen {
                            currentFlow = .main
                        }
                    }
                ))
                
            case .main:
//                MainARView()
                ARSceneView()
            }
        }
    }
}

struct MainARView: View {
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 16) {
                Text("🌌 ARchive 메인 공간")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                Text("온보딩, 로그인, 닉네임 설정까지 완벽하게 통과하셨습니다!")
                    .foregroundColor(.gray)
            }
        }
    }
}

#Preview {
    let _ = UserDefaults.standard.set(AppFlowState.onboarding.rawValue, forKey: "appFlowState")
    return OnboardingContainerView()
//    OnboardingView(currentFlow: .constant(AppFlowState.onboarding))
}
