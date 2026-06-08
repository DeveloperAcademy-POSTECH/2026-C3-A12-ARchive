//
//  OnboardingViewModel.swift
//  ARchive
//
//  Created by DS on 6/8/26.
//

import Foundation
import SwiftUI

@Observable
class OnboardingViewModel {
    var currentPage = 0
    
    let pages = [
        OnboardingPage(title: "현실 공간 위에 남기는\n자유로운 기록", imageName: "onboarding1"),
        OnboardingPage(title: "원하는 순간을 다시 꺼내보세요", imageName: "onboarding2"),
        OnboardingPage(title: "기억은 함께 할 때 \n더 특별하니까", imageName: "onboarding3")
    ]
    
    let chips = [
        OnboardingChip(text: "기록하기", textColor: .blue),
        OnboardingChip(text: "추억하기", textColor: .yellow),
        OnboardingChip(text: "공유하기", textColor: .pink)
    ]
    
    // 다음 페이지로 넘어가거나 로그인으로 이동하는 로직
    func handleNext(currentFlow: Binding<AppFlowState>) {
        if currentPage < pages.count - 1 {
            currentPage += 1
        } else {
            currentFlow.wrappedValue = .login
        }
    }
}
