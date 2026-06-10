//
//  NicknameSetupView.swift
//  ARchive
//
//  Created by DS on 6/8/26.
//

import SwiftUI

struct NicknameSetupView: View {
    @Binding var currentFlow: AppFlowState
    @State private var viewModel = NicknameSetupViewModel() // ViewModel 연결
    @FocusState private var isNicknameFocused: Bool
    
    var body: some View {
        VStack {
            VStack(alignment: .leading, spacing: 32) {
                Image(.logo)
                    .font(.system(size: 70))
                    .foregroundColor(.softWhite)
                
                Text("사용할 닉네임을\n입력해주세요")
                    .font(.SFProText.black.font(size: 28))
                    .foregroundColor(.softWhite)
                    .padding(.top, -10)
                
                TextField("", text: $viewModel.nickname, prompt: Text("ex.활기찬 으노")
                    .font(.SFProText.regular.font(size: 20))
                    .foregroundColor(.gray)
                )
                .focused($isNicknameFocused)
                .foregroundColor(.softWhite)
                .font(viewModel.nickname.isEmpty ? .SFProText.medium.font(size: 20) : .SFProText.semibold.font(size: 20))
                // onChange 로직은 ViewModel의 didSet으로 이동되어 코드가 깔끔해졌습니다!
                .padding(.bottom, -10)
                .padding(.top, 30)
                
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(.softWhite)
            }
            .padding(.top, 100)
            .padding(.horizontal, 10)
            
            Spacer()
            
            OnboardingButton(buttonText: "시작하기") {
                if viewModel.isValid {
                    viewModel.saveNickname()
                    withAnimation { currentFlow = .permissionGuide }
                }
            }
            .disabled(!viewModel.isValid)
            
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .padding(.horizontal, 20)
        .background(Color.blackBg.ignoresSafeArea())
        .contentShape(Rectangle())
        .onTapGesture {
            isNicknameFocused = false
        }
    }
}

#Preview {
    NicknameSetupView(currentFlow: .constant(.nickname))
}
