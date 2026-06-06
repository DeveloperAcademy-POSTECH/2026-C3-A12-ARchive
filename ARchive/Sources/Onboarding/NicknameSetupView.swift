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
        VStack(alignment: .leading, spacing: 32) {
            // 1. 상단 로고 (디자인 시안 참조)
            Image(.logo)
                .font(.system(size: 70))
                .foregroundColor(.white)
            
            // 2. 제목
            Text("사용할 닉네임을\n입력해주세요")
                .font(.SFProText.black.font(size: 28))
                .foregroundColor(.white)
                .padding(.top,-10)
            
            // 3. 입력창 (TextField)
            TextField("", text: $nickname, prompt: Text("ex.활기찬 으노").foregroundColor(.gray))
                .foregroundColor(.white)
                .font(.system(size: 28))
                .onChange(of: nickname) { nickname = String(nickname.prefix(10)) }
                .padding(.bottom, -20)
                .padding(.top,10)
            
            // 입력창 밑줄
            Rectangle()
                .frame(height: 1)
                .foregroundColor(.white)
            
            Spacer()
            
            // 4. 시작하기 버튼
            Button(action: {
                // 💡 여기서 닉네임 저장 로직 실행 후 리모컨 조작
                if !nickname.trimmingCharacters(in: .whitespaces).isEmpty {
//                                    withAnimation { hasSetNickname = true } // 💡 최종 메인 게이트 오픈!
                    withAnimation{  currentFlow = .main }
                }
            }) {
                Text("시작하기")
                    .font(.SFProText.semibold.font(size: 22))
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(nickname.isEmpty ? Color.gray : Color.white)
                    .foregroundColor(nickname.isEmpty ? .secondary : .black)
                .clipShape(RoundedRectangle(cornerRadius: 12))           }
            .disabled(nickname.isEmpty)
            .ignoresSafeArea(.keyboard, edges: .bottom) // 👈 이 코드가 있어야 키보드가 올라올 때 레이아웃이 덜컹거리지 않습니다.
        }
        .padding(.top,150)
        .padding(.horizontal,16)
        .background(Color.black.ignoresSafeArea())
    }
}

#Preview {
//    NicknameSetupView(hasSetNickname: .constant(false))
    NicknameSetupView(currentFlow: .constant(AppFlowState.nickname))
}
