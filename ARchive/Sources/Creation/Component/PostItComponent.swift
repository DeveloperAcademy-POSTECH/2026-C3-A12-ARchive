//
//  PostIt.swift
//  ARchive
//
//  Created by JENNA on 5/30/26.
//

import SwiftUI

struct PostItComponent: View {
    
    // 포스트잇 데이터
    let text: String
    let authorName: String
    let dateString: String
    let backgroundColor: Color
    let textColor: Color
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(text.isEmpty ? "" : text)
                .font(Font.SFProText.semibold.font(size: 20))
                .foregroundStyle(textColor)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
            
            // 하단 정보
            HStack {
                // 시스템 날짜 연동값 바인딩
                Text(dateString)
                    .font(Font.SFProText.regular.font(size: 15))
                    .foregroundColor(textColor)
                
                Spacer()
                
                // 작성자 연동값 바인딩
                Text(authorName)
                    .font(Font.SFProText.regular.font(size: 15))
                    .foregroundColor(textColor)
            }
        }
        .padding(24)
        .frame(width: 300, height: 300, alignment: .leading)
        .background(backgroundColor)
        .cornerRadius(18)
    }
}

#Preview {
    PostItComponent(
        text: "안녕하세요 제나나아아아입니다안녕하세요 제나나아아아입니다안녕하세요 제나나아아아입니다",
        authorName: "제나낭",
        dateString: "26.06.02(화)",
        backgroundColor: .yellow.opacity(0.2),
        textColor: Color(red: 0.52, green: 0.4, blue: 0)
    )
}
