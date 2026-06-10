//
//  PostIt.swift
//  ARchive
//
//  Created by JENNA on 5/30/26.
//

import SwiftUI

struct PostItComponent: View {
//    @AppStorage("userNickname") var myNickname: String = "닉네임"
    let postItModel : PostItModel
    var isCompact: Bool = false
    
    // 나중에 CloudKit에는 컬러 이름으로 저장하면 다시 매칭해주는게 필요함
    private var convertedColor: PostItColor {
            PostItColor(rawValue: postItModel.colorName) ?? .yellow
        }
    
    var body: some View {
        VStack(alignment: .leading) {
            Text(postItModel.text.isEmpty ? " " : postItModel.text)
                .font(Font.SFProText.semibold.font(size: 20))
                .foregroundStyle(convertedColor.textColor)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
            
            // 하단 정보
            if !isCompact {
                HStack {
                    // 시스템 날짜 연동값 바인딩
                    Text(postItModel.dateString)
                    Spacer()
                    // 작성자 연동값 바인딩
                    Text(postItModel.authorName)
                }
                .font(Font.SFProText.regular.font(size: 15))
                .minimumScaleFactor(0.5)
                .foregroundColor(convertedColor.textColor)
            }
        }
//        .padding(24)
        .padding(isCompact ? 12 : 24)
//        .frame(width: 300, height: 300, alignment: .leading)
        .background(convertedColor.color)
        .cornerRadius(18)
        .aspectRatio(1, contentMode: .fit)
    }
}

//#Preview {
//    PostItComponent(
//        postItModel: PostItModel
//    )
//}
