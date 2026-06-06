//
//  NicknameView.swift
//  ARchive
//
//  Created by DS on 6/1/26.
//

import SwiftUI

struct NicknameSetupView: View {
    // 💡 컨트롤 타워(ContainerView)에서 넘겨받을 리모컨
    @Binding var currentFlow: AppFlowState
//    @Binding var hasSetNickname: Bool
    
    // 💡 이 뷰의 진짜 주인: 사용자가 입력하는 닉네임 데이터
    @State private var nickname: String = ""
    
    var body: some View {
        VStack {
            //로고-텍스트 필드까지 VStack
            VStack(alignment: .leading, spacing: 32){
                Image(.logo)
                    .font(.system(size: 70))
                    .foregroundColor(.white)
                Text("사용할 닉네임을\n입력해주세요")
                    .font(.SFProText.black.font(size: 28))
                    .foregroundColor(.white)
                    .padding(.top,-10)
                //입력창 (TextField)
                TextField("", text: $nickname, prompt: Text("ex.활기찬 으노")
                    .font(.SFProText.regular.font(size: 20))
                    .foregroundColor(.gray)
                )
                    .foregroundColor(.white)
                    .font(nickname.isEmpty ? .SFProText.medium.font(size: 20) : .SFProText.black.font(size: 24))
                    .onChange(of: nickname) { nickname = String(nickname.prefix(10)) }
                    .padding(.bottom, -10)
                    .padding(.top,30)
                
                // 입력창 밑줄
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(.white)
            }
            .padding(.top,100)
            .padding(.horizontal,10)
            Spacer()
            
            OnboardingButton(buttonText: "시작하기") {
                // 💡 여기서 닉네임 저장 로직 실행 후 리모컨 조작
                if !nickname.trimmingCharacters(in: .whitespaces).isEmpty {
                    withAnimation{  currentFlow = .main }
                }
            }
            .disabled(nickname.isEmpty)
            .ignoresSafeArea(.keyboard, edges: .bottom) //키보드 고정
        }
        .padding(.horizontal,20)
        .background(Color.black.ignoresSafeArea())
    }
}

#Preview {
//    NicknameSetupView(hasSetNickname: .constant(false))
    NicknameSetupView(currentFlow: .constant(AppFlowState.nickname))
}
