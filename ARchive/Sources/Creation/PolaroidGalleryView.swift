//
//  PolaroidGalleryView.swift
//  ARchive
//
//  Created by JENNA on 5/31/26.
//

import SwiftUI

struct PolaroidGalleryView: View {
    
    let columns = [
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
        GridItem(.flexible(), spacing: 2),
    ]
    
    let dummyPhotos = Array(1...20)
    
    
    @State private var showCamera: Bool = false
    
    var body: some View {
        ZStack {
            // 사진 선택 모달 배경
            Rectangle()
                .foregroundStyle(Color.clear)
                .frame(maxWidth: .infinity) // TODO: 사진 길이에 맞게 조절?
                .background(.yellow.opacity(0.2))
                .cornerRadius(32)
                .shadow(color: .black.opacity(0.25), radius: 2, x: 0, y: 4)
            
            VStack {
                // 갤러리 타이틀
                HStack {
                    Text("갤러리")
                        .font(.SFProText.bold.font(size: 32))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 16)
                    
                    Spacer()
                }
                .padding(.bottom, 22)
                
                // 갤러리 그리드 레이아웃
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 2) {
                        ForEach (0..<dummyPhotos.count + 1, id: \.self) { index in
                            // 첫 번째 칸은 카메라 버튼
                            if index == 0 {
                                Button {
                                    showCamera = true
                                } label: {
                                    ZStack {
                                        Rectangle()
                                            .aspectRatio(1, contentMode: .fit)
                                            .foregroundColor(.gray)
                                        Image(systemName: "camera.fill")
                                            .font(.SFProText.heavy.font(size: 32))
                                            .foregroundStyle(.white)
                                    }
                                }
                            // 나머지는 불러온 사진으로
                            } else {
                                Color.gray
                                    .aspectRatio(1, contentMode: .fit)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 6)
            .padding(.top, 52)
        }
        .sheet(isPresented: $showCamera) {
            // 스위치가 true가 되면 우리가 만든 진짜 카메라 포장지를 화면에 띄웁니다.
            ImagePicker()
        }
    }
}

// 💡 UIKit의 카메라 창을 SwiftUI에서 쓸 수 있게 포장해 주는 정석 코드
struct ImagePicker: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        // .photoLibrary로 바꾸면 갤러리가 됨
        picker.sourceType = .camera
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
}

#Preview {
    PolaroidGalleryView()
}
