import SwiftUI
import PhotosUI

struct PhotoSelectionTrigger: View {
    @Binding var isPresented: Bool
    @Binding var selectedImage: UIImage   // 최종 선택된 사진
    
    // 선택된 임시 아이템 박스
    @State private var imageSelection: PhotosPickerItem? = nil
    
    @State private var showCamera = false
    @State private var showGallery = false
    
    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
        
            .confirmationDialog(
                "사진 가져오기",
                isPresented: $isPresented,
                titleVisibility: .hidden
            ) {
                Button("사진 찍기") { showCamera = true }
                Button("사진 보관함") { showGallery = true }
                Button("취소", role: .cancel) {}
            } message: {
                Text("폴라로이드에 넣을 사진을 선택해주세요.")
            }
            
            .fullScreenCover(isPresented: $showCamera) {
                ImagePicker(image: $selectedImage, isShown: $showCamera, sourceType: .camera)
                    .ignoresSafeArea() // 노치 영역까지 채우게
            }
            
            // PhotosPicker 사용
            .photosPicker(isPresented: $showGallery, selection: $imageSelection, matching: .images)
            
            // PhotosPickerItem에서 Data -> UIImage
            .onChange(of: imageSelection) { oldValue, newValue in
                guard let newValue else { return }
                
                newValue.loadTransferable(type: Data.self) { result in
                    switch result {
                    case .success(let data):
                        if let data = data, let uiImage = UIImage(data: data) {
                            // 메인스레드에서 부모 뷰로 전달
                            DispatchQueue.main.async {
                                self.selectedImage = uiImage
                                self.imageSelection = nil
                            }
                        }
                    case .failure(let error):
                        print("데이터 로드 실패: \(error.localizedDescription)")
                    }
                }
            }
    }
}
