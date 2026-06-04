//
//  OnboardingViewModel.swift
//  ARchive
//
//  Created by DS on 6/4/26.
//

// OnboardingViewModel.swift
import SwiftUI

@Observable
class OnboardingViewModel {
    // 현재 보고 있는 페이지 번호
    var currentPage: Int = 0
    
    // 보여줄 페이지 데이터 목록
    let pages = [
        OnboardingPage(title: "현실 공간 위에 남기는\n자유로운 기록", imageName: "onboarding1"),
        OnboardingPage(title: "원하는 순간을 다시 꺼내보세요", imageName: "onboarding2"),
        OnboardingPage(title: "기억은 함께 할 때 \n더 특별하니까", imageName: "onboarding3")
    ]
    
    // 💡 계산 로직 1: 지금이 마지막 페이지인지 판별
    var isLastPage: Bool {
        currentPage == pages.count - 1
    }
    
    // 💡 계산 로직 2: 버튼에 들어갈 텍스트 결정
    var buttonTitle: String {
        isLastPage ? "시작하기" : "다음으로"
    }
    
    // 💡 액션 로직: 다음 페이지로 넘기기
    func advancePage() {
        if !isLastPage {
            currentPage += 1
        }
    }
}
