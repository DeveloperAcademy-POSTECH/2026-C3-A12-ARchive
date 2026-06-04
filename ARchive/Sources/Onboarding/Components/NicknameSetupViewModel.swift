//
//  NicknameSetupViewModel.swift
//  ARchive
//
//  Created by DS on 6/4/26.
//

// NicknameSetupViewModel.swift
import SwiftUI

@Observable
class NicknameSetupViewModel {
    var nickname: String = ""
    
    // 💡 닉네임이 비어있거나 공백만 있는지 검사하는 비즈니스 로직
    var isNicknameInvalid: Bool {
        nickname.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    // 💡 현재 글자 수 계산
    var currentCount: Int {
        nickname.count
    }
    
    // 💡 글자 수 제한 규칙 실행
    func limitNicknameLength() {
        if nickname.count > 10 {
            nickname = String(nickname.prefix(10))
        }
    }
}
