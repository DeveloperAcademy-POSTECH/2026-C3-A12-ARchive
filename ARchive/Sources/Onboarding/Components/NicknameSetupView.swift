//
//  NicknameView.swift
//  ARchive
//
//  Created by DS on 6/1/26.
//

// NicknameSetupView.swift
import SwiftUI

struct NicknameSetupView: View {
    @Binding var currentFlow: AppFlowState
    
    // 💡 뷰모델(웨이터) 장착!
    @State private var viewModel = NicknameSetupViewModel()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 32) {
            Image(systemName: "square.grid.3x3.topleft.filled")
                .font(.system(size: 70))
                .foregroundColor(.white)
            
            Text("사용할 닉네임을\n입력해주세요")
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.white)
            
            VStack(spacing: 8) {
                HStack(alignment: .bottom) {
                    TextField("", text: $viewModel.nickname, prompt: Text("활기찬 으노").foregroundColor(.gray))
                        .foregroundColor(.white)
                        .font(.system(size: 28))
                        .onChange(of: viewModel.nickname) { _, _ in
                            viewModel.limitNicknameLength()
                        }
                    
                    Text("\(viewModel.currentCount)/10")
                        .font(.body)
                        .foregroundColor(.gray)
                }
                
                Rectangle()
                    .frame(height: 1)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            Button(action: {
                withAnimation { currentFlow = .main }
            }) {
                Text("시작하기")
                    .font(.title2.bold())
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(viewModel.isNicknameInvalid ? Color.gray : Color.white)
                    .foregroundColor(viewModel.isNicknameInvalid ? .white : .black)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
            .disabled(viewModel.isNicknameInvalid)
        }
        .padding(24)
        .background(Color.black.ignoresSafeArea())
        .ignoresSafeArea(.keyboard, edges: .bottom)
    }
}
#Preview {
    NicknameSetupView(currentFlow: .constant(AppFlowState.nickname))
//    NicknameSetupView(hasSetNickname: .constant(false))
//    NicknameSetupView(currentFlow: .constant(AppFlowState.nickname))
}
