//
//  LoginViewModel.swift
//  ARchive
//
//  Created by DS on 6/8/26.
//

import SwiftUI
import AuthenticationServices

@Observable
class LoginViewModel {
    // 로그인 결과 처리 로직
    func handleLoginResult(_ result: Result<ASAuthorization, Error>, onSuccess: () -> Void) {
        switch result {
        case .success(_):
            onSuccess()
        case .failure(let error):
            print("❌ 애플 로그인 에러 이유: \(error.localizedDescription)")
        }
    }
}
