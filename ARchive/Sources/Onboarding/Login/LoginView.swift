//
//  LoginView.swift
//  ARchive
//
//  Created by DS on 6/8/26.
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @Binding var currentFlow: AppFlowState
    @State private var viewModel = LoginViewModel() // ViewModel 연결
    
    var body: some View {
        ZStack {
            Color.blackBg.ignoresSafeArea()
            VStack {
                Image(.logo)
                    .padding(.top, 330)
                    
                Spacer()
                
                SignInWithAppleButton(.continue) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    viewModel.handleLoginResult(result) {
                        withAnimation { currentFlow = .nickname }
                    }
                }
                .signInWithAppleButtonStyle(.white)
                .frame(height: 58)
                .clipShape(.capsule)
                .padding(.horizontal, 24)
                .padding(.bottom, 10)
            }
        }
    }
}

#Preview {
    LoginView(currentFlow: .constant(.login))
}
