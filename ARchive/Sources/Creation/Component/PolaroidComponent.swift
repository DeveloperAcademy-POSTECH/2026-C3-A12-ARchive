//
//  Polaroid.swift
//  ARchive
//
//  Created by JENNA on 5/30/26.
//

import SwiftUI

struct PolaroidComponent: View {
    
    // 데이터
    let text: String
    let image: UIImage? // 사진이 없을 수도 있어서 옵셔널로 처리
    let authorName: String
    let dateString: String
    
    var body: some View {
        VStack {
            HStack {
                // 시스템 날짜 연동
                Text(dateString)
                    .font(Font.custom("SFProText-regular", size: 15))
                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.4))
                
                Spacer()
                
                // 작성자 연동
                Text(authorName)
                    .font(Font.custom("SFProText-regular", size: 15))
                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.4))
            }
            
            // 사진 영역
            if let image = image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 260, height: 260)
                    .clipped()
            } else {
                Rectangle()
                    .foregroundStyle(.clear)
                    .frame(width: 260, height: 260)
                    .background(.gray.opacity(0.3))
            }
            
            Spacer()
            
            Text(text.isEmpty ? "" : text)
                .font(Font.SFProText.semibold.font(size: 20))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()

        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(width: 300, height: 420, alignment: .center)
        .background(Color(red: 0.98, green: 0.98, blue: 0.98))
        .cornerRadius(10)
    }
    
}

#Preview {
    PolaroidComponent(
        text: "C3 십이지장 파이팅",
        image: nil, // 테스트용 시스템 이미지
        authorName: "제나낭",
        dateString: "26.06.02(화)"
    )
}
