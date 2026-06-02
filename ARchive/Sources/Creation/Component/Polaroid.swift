//
//  Polaroid.swift
//  ARchive
//
//  Created by JENNA on 5/30/26.
//

import SwiftUI

struct Polaroid: View {
    
    @State private var inputText: String = ""
    @State private var showGallery: Bool = false
    
    @State private var polaroidImage: UIImage = UIImage()
    
    var body: some View {
        VStack {
            HStack {
                //TODO: 시스템 날짜 연동
                Text("26.05.30(토)")
                    .font(.SFProText.regular.font(size: 15))
                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.4))
                
                Spacer()
                
                //TODO: 작성자 연동
                Text("제나낭")
                    .font(.SFProText.regular.font(size: 15))
                    .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.4))
            }
            
            //TODO: 사진
//            Rectangle()
//                .foregroundStyle(.clear)
//                .frame(width: 260, height: 260)
//                .background(.gray.opacity(0.3))
//                .onTapGesture {
//                    showGallery.toggle()
//                }
            if polaroidImage != UIImage() {
                Image(uiImage: polaroidImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 260, height: 260)
                    .clipped()
                    .onTapGesture {
                        showGallery = true
                    }
            } else {
                // 사진이 아직 없을 때 보여줄 기존 회색 사각형
                Rectangle()
                    .foregroundStyle(.clear)
                    .frame(width: 260, height: 260)
                    .background(.gray.opacity(0.3))
                    .onTapGesture {
                        showGallery = true
                    }
            }
            
            Spacer()
            
            // TODO: 한 줄 텍스트 제한 적용
            TextField("내용을 입력하세요", text: $inputText)
                .font(.SFProText.semibold.font(size: 20))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
            
            // TODO: 글자 수 보이게
            Text("15/15")
                .font(.SFProText.regular.font(size: 11))
                .kerning(0.06)
                .foregroundColor(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.5))
                .frame(maxWidth: .infinity, alignment: .trailing)
            

            
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 16)
        .frame(width: 300, height: 420, alignment: .center)
        .background(.yellow.opacity(0.1))
        .cornerRadius(10)
        .sheet(isPresented: $showGallery) {
                // 스위치가 true가 되면 제나님이 만든 갤러리 화면을 아래서 위로 올립니다!
                PolaroidGalleryView(selectedImage: $polaroidImage)
        }
    }
    
}

#Preview {
    Polaroid()
}
