//
//  SwiftUIView.swift
//  ARchive
//
//  Created by DS on 6/1/26.
//

import SwiftUI



struct ContainerView: View {
    // 💡 기기에 영구 저장되는 상태 값 (앱을 껐다 켜도 기억함)
    @AppStorage("hasCompletedOnboarding") var hasCompletedOnboarding: Bool = false
    @AppStorage("isAppleAuthenticated") var isAppleAuthenticated: Bool = false
    @AppStorage("hasSetNickname") var hasSetNickname: Bool = false
    
    var body: some View {
        ZStack {
            if !hasCompletedOnboarding {
                // 1. 아직 온보딩 안 본 사람
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            } else if !isAppleAuthenticated {
                // 2. 온보딩은 봤는데 로그인 안 한 사람
                LoginView(isAppleAuthenticated: $isAppleAuthenticated)
            } else if !hasSetNickname {
                // 3. 로그인은 했는데 닉네임 아직인 사람
                NicknameSetupView(hasSetNickname: $hasSetNickname)
            } else {
                // 4. 모든 준비 완료! 드디어 메인 뷰 진입
                MainARView()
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
    // 💡 프리뷰가 켜질 때 온보딩 기기 저장소 값을 강제로 false로 세팅해서 실행!
    let _ = UserDefaults.standard.set(false, forKey: "hasCompletedOnboarding")
    let _ = UserDefaults.standard.set(true, forKey: "isAppleAuthenticated")
    let _ = UserDefaults.standard.set(false, forKey: "hasSetNickname")
    
    return ContainerView()
}
