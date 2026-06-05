//
//  SwiftUIView.swift
//  ARchive
//
//  Created by DS on 5/30/26.
//

// OnboardingView.swift
import SwiftUI

struct OnboardingView: View {
    @Binding var currentFlow: AppFlowState
    @State private var viewModel = OnboardingViewModel()
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack {
                Spacer()
                
                // 슬라이드 영역
                TabView(selection: $viewModel.currentPage) {
                    ForEach(Array(viewModel.pages.enumerated()), id: \.offset) { index, page in
                        VStack(spacing: 32) {
                            Text(page.title)
                                .font(.largeTitle.bold())
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                            
                            Image(page.imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(height: 300)
                        }
                        .padding(.horizontal, 24)
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // 캡슐 인디케이터
                HStack(spacing: 8) {
                    ForEach(0..<viewModel.pages.count, id: \.self) { index in
                        Capsule()
                            .fill(viewModel.currentPage == index ? Color.white : Color.gray.opacity(0.5))
                            .frame(width: viewModel.currentPage == index ? 20 : 6, height: 6)
                            .animation(.easeInOut, value: viewModel.currentPage)
                    }
                }
                
                Spacer()
                
                // 하단 내비게이션 버튼
                Button {
                    withAnimation {
                        // 💡 뷰는 "마지막 페이지면 화면 넘기고, 아니면 페이지 넘겨줘!"라고 지시만 합니다.
                        if viewModel.isLastPage {
                            currentFlow = .login
                        } else {
                            viewModel.advancePage()
                        }
                    }
                } label: {
                    // 💡 버튼 이름도 웨이터가 정해준 대로 그냥 받아옵니다.
                    Text(viewModel.buttonTitle)
                        .font(.headline)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
    }
}

#Preview {
    //    OnboardingView(hasCompletedOnboarding: .constant(false))
    OnboardingView(currentFlow: .constant(AppFlowState.onboarding))
}
