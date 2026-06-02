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
    @State private var capturedImage: UIImage = UIImage()
    @Binding var selectedImage: UIImage
    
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
            ImagePicker(image: $capturedImage, isShown: $showCamera)
        }
        .onChange(of: capturedImage) { newImage in
            selectedImage = newImage
        }
    }
}

class ImagePickerCoordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
    @Binding var image: UIImage  // 최종 배달할 사진 보관함
    @Binding var isShown: Bool   // 카메라 창을 닫을 때 쓸 스위치
    
        init(image: Binding<UIImage>, isShown: Binding<Bool>) {
            self._image = image
            self._isShown = isShown
        }
    
    // 유저가 카메라로 사진을 찍고 Use Photo를 눌렀을 때 자동으로 실행되는 함수
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let uiImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            image = uiImage
            isShown = false
        }
    }
}

// UIViewControllerRepresentable로 UIKit을 SwiftUI에서 사용할 수 있음
//struct ImagePicker: UIViewControllerRepresentable {
//    func makeUIViewController(context: Context) -> UIImagePickerController {
//        let picker = UIImagePickerController()
//        // .photoLibrary로 바꾸면 갤러리가 됨
//        picker.sourceType = .camera
//        return picker
//    }
//    
//    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
//}
struct ImagePicker: UIViewControllerRepresentable {
    typealias Coordinator = ImagePickerCoordinator
    
    @Binding var image: UIImage
    @Binding var isShown: Bool
    
    var sourceType: UIImagePickerController.SourceType = .camera
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {}
    
    func makeCoordinator() -> ImagePicker.Coordinator {
        return ImagePickerCoordinator(image: $image, isShown: $isShown)
    }
}

//#Preview {
//    PolaroidGalleryView()
//}
