//
//  PostItModel.swift
//  ARchive
//
//  Created by JENNA on 6/2/26.
//

import Foundation
import SwiftUI

struct PostItModel {
    var text: String
    var authorName: String
    var dateString: String
    var colorName: String
    
    init(text: String, authorName: String? = nil, dateString: String? = nil, colorName: String) {
        self.text = text
//        self.authorName = authorName
        self.colorName = colorName
        
        if let providedName = authorName {
            self.authorName = providedName
        } else {
            self.authorName = UserDefaults.standard.string(forKey: "userNickname") ?? "알 수 없음"
        }
        
        if let providedDate = dateString {
            self.dateString = providedDate
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "yy.MM.dd(E)"
            formatter.locale = Locale(identifier: "ko_KR")
            
            self.dateString = formatter.string(from: Date())
        }
    }
}

enum PostItColor: String, CaseIterable, Identifiable {
    case yellow, red, black, blue, white
    
    var id: String { self.rawValue }
    
    // 포스트잇 배경색
    var color: Color {
        switch self {
        case .yellow: return Color(red: 1, green: 0.93, blue: 0.18)
        case .red: return Color(red: 1, green: 0.55, blue: 0.55)
        case .blue: return Color(red: 0.3, green: 0.67, blue: 1)
        case .white: return Color(red: 0.98, green: 0.98, blue: 0.98)
        case .black: return Color(red: 0.08, green: 0.08, blue: 0.08)
        }
    }
    
    // 포스트잇 텍스트색
    var textColor: Color {
        switch self {
        case .yellow: return Color(red: 0.52, green: 0.4, blue: 0)
        case .red: return Color(red: 0.54, green: 0, blue: 0)
        case .blue: return Color(red: 0, green: 0.24, blue: 0.44)
        case .black: return Color(red: 0.98, green: 0.98, blue: 0.98)
        case .white: return Color(red: 0.07, green: 0.07, blue: 0.07)
        }
    }
}
