//
//  LoginView.swift
//  ARchive
//
//  Created by DS on 5/31/26.
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @Binding var currentFlow: AppFlowState
//    @Binding var isAppleAuthenticated: Bool
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack {
                Image(systemName: "square.grid.3x3.topleft.filled")
                    .font(.system(size: 70))
                    .foregroundColor(.white)
                    .padding(.bottom, 10)
                Spacer()
                SignInWithAppleButton(.continue) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    switch result {
                    case .success(_):
                        withAnimation { currentFlow = .nickname }
                    case .failure(let error):
                        // 🚨 시트가 안 뜨거나 에러가 나면 Xcode 하단 콘솔창에 이유가 찍힙니다!
                        print("❌ 애플 로그인 에러 이유: \(error.localizedDescription)")
                    }
                }
                .signInWithAppleButtonStyle(.white)
                .frame(height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 24)
                .padding(.bottom, 50)
            }
        }
    }
}

#Preview {
//    LoginView(isAppleAuthenticated: .constant(false))
    LoginView(currentFlow: .constant(AppFlowState.login))
}
