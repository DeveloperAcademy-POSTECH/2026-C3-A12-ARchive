//
//  LoginView.swift
//  ARchive
//
//  Created by DS on 5/31/26.
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @Binding var isAppleAuthenticated: Bool
    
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
                    if case .success(_) = result {
                                                        withAnimation { isAppleAuthenticated = true } // 💡 로그인 인증 완료 쾅!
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
    LoginView(isAppleAuthenticated: .constant(false))
}
