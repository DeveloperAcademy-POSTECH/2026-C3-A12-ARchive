//
//  LoginViewModel.swift
//  ARchive
//
//  Created by DS on 6/4/26.
//

import SwiftUI
import AuthenticationServices

@Observable 
class LoginViewModel {
    // 로딩 상태, 에러 메시지 등 화면에 영향을 주는 상태 관리
    var isLoading = false
    var errorMessage: String? = nil
    
    // 애플 로그인 결과를 처리하는 '로직'만 담당
    func handleAppleLoginResult(_ result: Result<ASAuthorization, Error>, onSuccess: () -> Void) {
        switch result {
        case .success(_):
            // 1. 로딩 시작
            self.isLoading = true
            // 2. 서버에 토큰 전송, 키체인 저장 등 복잡한 작업 수행
            // ... 작업 완료 후 ...
            self.isLoading = false
            onSuccess() // 3. 뷰에게 "성공했으니 화면 넘겨!" 라고 알림
            
        case .failure(let error):
            self.errorMessage = error.localizedDescription
            print("❌ 애플 로그인 에러: \(error.localizedDescription)")
        }
    }
}
