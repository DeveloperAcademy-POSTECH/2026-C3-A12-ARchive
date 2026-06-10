//
//  NicknameSetupViewModel.swift
//  ARchive
//
//  Created by DS on 6/8/26.
//

import SwiftUI

@Observable
class NicknameSetupViewModel {
    var nickname: String = UserDefaults.standard.string(forKey: "userNickname") ?? "" {
        didSet {
            // 10자 제한 로직을 뷰가 아닌 뷰모델에서 처리
            if nickname.count > 10 {
                nickname = String(nickname.prefix(10))
            }
        }
    }
    
    // 유효성 검사 프로퍼티
    var isValid: Bool {
        !nickname.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    func saveNickname() {
        UserDefaults.standard.set(nickname, forKey: "userNickname")
    }
}
