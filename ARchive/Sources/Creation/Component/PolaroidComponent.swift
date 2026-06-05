//
//  Polaroid.swift
//  ARchive
//
//  Created by JENNA on 5/30/26.
//

import SwiftUI

struct PolaroidComponent: View {
    let polaroidModel: PolaroidModel
    
    var isCompact: Bool = false
    
    var body: some View {
        VStack {
            if !isCompact {
                HStack {
                    Text(polaroidModel.dateString)
                    Spacer()
                    Text(polaroidModel.authorName)
                }
                .font(Font.custom("SFProText-regular", size: 15))
                .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.4))
                .minimumScaleFactor(0.5)
            }
            
            // 사진 영역
            if let image = polaroidModel.image {
                Rectangle()
                    .fill(Color.clear)
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                    )
                    .clipped()
            } else {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .aspectRatio(1, contentMode: .fit)
            }
            
            Spacer()
            
            Text(polaroidModel.text.isEmpty ? " " : polaroidModel.text)
                .font(Font.SFProText.semibold.font(size: 20))
                .foregroundColor(.black)
                .minimumScaleFactor(0.5)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()

        }
        .padding(.horizontal, isCompact ? 8 : 24)
        .padding(.vertical, isCompact ? 8 : 16)
        .background(Color(red: 0.98, green: 0.98, blue: 0.98))
        .cornerRadius(isCompact ? 4 : 10)
        .aspectRatio(3.0 / 4.0, contentMode: .fit)
    }
    
}

//#Preview {
//    PolaroidComponent(
//        polaroidModel: PolaroidModel
//    )
//}
