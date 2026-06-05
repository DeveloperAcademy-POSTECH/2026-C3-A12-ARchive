//
//  LoginView.swift
//  ARchive
//
//  Created by DS on 6/4/26.
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @Binding var currentFlow: AppFlowState
    @State private var viewModel = LoginViewModel() // 웨이터 고용
    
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
                    // 복잡한 처리는 뷰모델(웨이터)에게 던져버립니다!
                    viewModel.handleAppleLoginResult(result) {
                        withAnimation { currentFlow = .nickname }
                    }
                }
                .signInWithAppleButtonStyle(.white)
                .frame(height: 56)
                .disabled(viewModel.isLoading)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 24)
                .padding(.bottom, 50)            }
            
            // 로딩 중이면 스피너 표시 등 UI 처리가 아주 깔끔해집니다.
            if viewModel.isLoading {
                Color.black.opacity(0.5).ignoresSafeArea() // 배경 살짝 어둡게
                ProgressView("로그인 중...")
                    .tint(.white)
                    .foregroundColor(.white)
            }
        }
        .alert("로그인 실패", isPresented: Binding(
                    get: { viewModel.errorMessage != nil },
                    set: { _ in viewModel.errorMessage = nil }
                )) {
                    Button("확인", role: .cancel) { }
                } message: {
                    if let errorMsg = viewModel.errorMessage {
                        Text(errorMsg)
                    }
                }
            }
        }
