//
//  PostIt.swift
//  ARchive
//
//  Created by JENNA on 5/30/26.
//

import SwiftUI

struct PostIt: View {
    
    @State private var contentText: String = ""
    
    var body: some View {
        VStack(alignment: .leading) {
            // 메인 내용
            ZStack(alignment: .topLeading) {
                TextEditor(text: $contentText)
                    .scrollContentBackground(.hidden)
                    .font(.SFProText.semibold.font(size: 20))
                    .foregroundStyle(Color(red: 0.52, green: 0.4, blue: 0))
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                // 글자가 비어있을 경우 placeholder
                if contentText.isEmpty {
                    Text("내용을 입력하세요")
                        .font(.SFProText.semibold.font(size: 20))
                        .foregroundStyle(Color(red: 0.52, green: 0.4, blue: 0).opacity(0.5))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 8)
                }
            }
            Spacer()
            
            HStack {
                //TODO: 시스템 날짜 연동
                Text("26.05.30(토)")
                    .font(.SFProText.regular.font(size: 15))
                    .foregroundColor(Color(red: 0.9, green: 0.71, blue: 0))
                
                Spacer()
                
                //TODO: 작성자 연동
                Text("제나낭")
                    .font(.SFProText.regular.font(size: 15))
                    .foregroundColor(Color(red: 0.9, green: 0.71, blue: 0))
            }
        }
        .padding(24)
        .frame(width: 300, height: 300, alignment: .leading)
        .background(Color(red: 1, green: 0.93, blue: 0.18))
        .cornerRadius(18)
    }
}

#Preview {
    PostIt()
}
