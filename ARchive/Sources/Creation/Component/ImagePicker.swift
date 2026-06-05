//
//  ImagePicker.swift
//  ARchive
//
//  Created by JENNA on 6/5/26.
//

import Foundation

import SwiftUI
import Photos

class ImagePickerCoordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
    @Binding var image: UIImage
    @Binding var isShown: Bool
    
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
