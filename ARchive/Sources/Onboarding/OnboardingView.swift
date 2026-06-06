//
//  SwiftUIView.swift
//  ARchive
//
//  Created by DS on 5/30/26.
//
import SwiftUI

// 1️⃣ 데이터 모델 정의 (기존 구조 유지)
struct OnboardingPage {
    let title: String
    let imageName: String
}

struct OnboardingView: View {
    // 💡 기기 내부 저장소에 온보딩 완료 여부 기억
//    @Binding var hasCompletedOnboarding: Bool // 💡 컨트롤 타워의 값을 바꿀 수 있는 열쇠
    @Binding var currentFlow: AppFlowState
    @State private var currentPage = 0
    
    private let pages = [
        OnboardingPage(title: "현실 공간 위에 남기는\n자유로운 기록",
                       // 현실 공간이 새로운 캔버스로
                       imageName: "onboarding1"),
        OnboardingPage(title: "원하는 순간을 다시 꺼내보세요",
                       imageName: "onboarding2"),
        OnboardingPage(title: "기억은 함께 할 때 \n더 특별하니까",
                       imageName: "onboarding3")
    ]
    
    var body: some View {
            // 처음 앱을 켠 유저에게 보여주는 세련된 온보딩 화면
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack {
                    Spacer()
                    
                    // 슬라이드 영역
                    TabView(selection: $currentPage) {
                        ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                            VStack(spacing: 32) {
                                Text(page.title)
                                    .font(.largeTitle.bold())
                                    .foregroundStyle(.white)
                                    .multilineTextAlignment(.center) // 가독성을 위해 정렬 수
                                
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
                    
                    // 🔥 직접 만드신 멋진 인디케이터 캡슐
                    HStack(spacing: 8) {
                        ForEach(0..<pages.count, id: \.self) { index in
                            Capsule()
                                .fill(currentPage == index ? Color.white : Color.gray.opacity(0.5))
                                .frame(width: currentPage == index ? 20 : 6, height: 6)
                                .animation(.easeInOut, value: currentPage)
                        }
                    }
                    
                    Spacer()
                    
                    // 하단 내비게이션 버튼
                    Button {
                        if currentPage < pages.count - 1 {
                            // 아직 마지막 페이지가 아니면 다음 페이지로 이동
                            withAnimation {
                                currentPage += 1                            }
                        } else {
                            // 🎉 마지막 페이지에서 누르면 드디어 홈으로 진입하며 데이터 저장!
                            withAnimation {
//                                hasCompletedOnboarding = true
                                currentFlow = .login
                            }
                        }
                    } label: {
                        Text(currentPage == pages.count - 1 ? "시작하기" : "다음으로")
                            .font(.SFProText.black.font(size: 20))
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
