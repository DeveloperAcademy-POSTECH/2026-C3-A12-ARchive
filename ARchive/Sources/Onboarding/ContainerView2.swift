////
////  ContainerView2.swift
////  ARchive
////
////  Created by DS on 6/1/26.
////
//
//import SwiftUI
//
//// 💡 1. 앱의 진입 흐름을 정의하는 Enum 만들기 (숫자로 저장되도록 Int 채택)
//enum AppFlowState: Int {
//    case onboarding = 0  // 1단계: 온보딩 슬라이드
//    case login = 1       // 2단계: 애플 로그인
//    case nickname = 2    // 3단계: 닉네임 설정
//    case main = 3        // 4단계: AR 메인 화면
//}
//
//struct ContainerView2: View {
//    // 💡 2. 3개였던 Bool 변수를 단 '하나'의 숫자로 매핑해 보관! (기본값은 0번 온보딩)
//    @AppStorage("appFlowState") var currentFlow: AppFlowState = .onboarding
//    
//    var body: some View {
//        ZStack {
//            // 💡 3. switch문을 쓰면 오타 없이 완벽하게 분기 처리가 가능합니다.
//            switch currentFlow {
//            case .onboarding:
//                // 💡 다음 단계로 넘길 때 리모컨으로 .login을 찔러 넣어줍니다.
//                OnboardingView(currentFlow: $currentFlow)
//                
//            case .login:
//                LoginView(currentFlow: $currentFlow)
//                
//            case .nickname:
//                NicknameSetupView(currentFlow: $currentFlow)
//                
//            case .main:
//                MainARView()
//            }
//        }
//    }
//}
//#Preview {
//    // 💡 프리뷰가 켜질 때 온보딩 기기 저장소 값을 강제로 false로 세팅해서 실행!
//    let _ = UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
//    let _ = UserDefaults.standard.set(true, forKey: "isAppleAuthenticated")
//    let _ = UserDefaults.standard.set(false, forKey: "hasSetNickname")
//    
//    return ContainerView2()
//}
