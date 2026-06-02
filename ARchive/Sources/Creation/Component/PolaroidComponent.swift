//
//  Polaroid.swift
//  ARchive
//
//  Created by JENNA on 5/30/26.
//

import SwiftUI

struct PolaroidComponent: View {
    let polaroidModel: PolaroidModel
    
    var body: some View {
        VStack {
            HStack {
                // 시스템 날짜 연동
                Text(polaroidModel.dateString)
                    .font(Font.custom("SFProText-regular", size: 15))
                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.4))
                
                Spacer()
                
                // 작성자 연동
                Text(polaroidModel.authorName)
                    .font(Font.custom("SFProText-regular", size: 15))
                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.4))
            }
            
            // 사진 영역
            if let image = polaroidModel.image {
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
            
            Text(polaroidModel.text.isEmpty ? "" : polaroidModel.text)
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

//#Preview {
//    PolaroidComponent(
//        polaroidModel: PolaroidModel
//    )
//}
