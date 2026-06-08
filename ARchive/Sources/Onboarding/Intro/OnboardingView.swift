//
//  OnboardingView.swift
//  ARchive
//
//  Created by DS on 6/8/26.
//

import Foundation
import SwiftUI

struct OnboardingView: View {
    @Binding var currentFlow: AppFlowState
    @State private var viewModel = OnboardingViewModel() // ViewModel 연결
    
    var body: some View {
        ZStack {
            Color.blackBg.ignoresSafeArea()
            
            VStack {
                TabView(selection: $viewModel.currentPage) {
                    ForEach(Array(viewModel.pages.enumerated()), id: \.offset) { index, page in
                        VStack(spacing: 32) {
                            VStack(spacing: 0) {
                                //상단 칩
                                viewModel.chips[index]
                                    .padding(.bottom, 20)
                                //온보딩 텍스트
                                Text(page.title)
                                    .font(.SFProText.medium.font(size: 34))
                                    .foregroundStyle(.softWhite)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.top, 50)
                            
                            Spacer()
                            
                            Image(page.imageName)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: .infinity)
                        }
                        .tag(index)
                        .padding(.bottom, 50)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                HStack(spacing: 8) {
                    ForEach(0..<viewModel.pages.count, id: \.self) { index in
                        Capsule()
                            .fill(viewModel.currentPage == index ? Color.softWhite : Color.gray.opacity(0.5))
                            .frame(width: viewModel.currentPage == index ? 20 : 6, height: 6)
                            .animation(.easeInOut, value: viewModel.currentPage)
                    }
                }
                .padding(.bottom, 30)
                
                OnboardingButton(buttonText: viewModel.currentPage == viewModel.pages.count - 1 ? "시작하기" : "다음으로") {
                    withAnimation {
                        viewModel.handleNext(currentFlow: $currentFlow)
                    }
                }
                .padding(.bottom, 10)
            }
            .padding(.horizontal, 20)
        }
    }
}

#Preview {
    OnboardingView(currentFlow: .constant(.onboarding))
}
