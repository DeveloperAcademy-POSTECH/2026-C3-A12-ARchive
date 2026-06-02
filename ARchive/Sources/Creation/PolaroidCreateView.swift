//
//  PolaroidCreationView.swift
//  ARchive
//
//  Created by JENNA on 5/29/26.
//

import SwiftUI

struct PolaroidCreateView: View {
    @State private var inputText: String = ""
    @State private var showGallery: Bool = false
    @State private var polaroidImage: UIImage = UIImage()
    
    // 폴라로이드 글자 수 제한
    let maxCharacterLimit: Int = 15
    
//    var isButtonDisabled: Bool {
//        inputText.isEmpty
//    }
    
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                
                ZStack (alignment: .top) {
                    PolaroidComponent(
                        text: "",
                        image: polaroidImage == UIImage() ? nil : polaroidImage,
                        authorName: "제나낭", // TODO: 실제 연동 필요
                        dateString: "26.06.02(화)" // TODO: 실제 연동 필요
                    )
                    
                    VStack {
                        Rectangle()
                            .foregroundStyle(.clear)
                            .frame(width: 260, height: 260)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                showGallery = true
                            }
                            .padding(.top, 45)
                        
                        Spacer()
                        
                        // 한 줄 텍스트 입력
                        TextField("내용을 입력하세요", text: $inputText)
                            .font(Font.custom("SFProText-semibold", size: 20))
                            .foregroundColor(.black)
                            .frame(width: 250, alignment: .leading)
                            .onChange(of: inputText) { oldValue, newValue in
                                // 15자 제한 로직
                                if newValue.count > maxCharacterLimit {
                                    inputText = String(newValue.prefix(maxCharacterLimit))
                                }
                            }
                        
                        Spacer()
                        
                        // 글자 수 실시간 표시
                        Text("\(inputText.count)/\(maxCharacterLimit)")
                            .font(Font.custom("SFProText-regular", size: 11))
                            .foregroundStyle(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.4))
                            .frame(width: 250, alignment: .trailing) // 오른쪽 아래 정렬
                            .padding(.bottom, 16)
                    }
                    .frame(width: 300, height: 420)
                }
                
                Spacer()
                
                // 상단 툴바
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                // TODO: CloudKit 저장 함수 연결
                                savePolaroid()
                                print("폴라로이드 저장하기")
                                //                        isFocused = false
                            } label: {
                                Image(systemName: "checkmark")
                            }
                            .buttonStyle(.borderedProminent)
                            .buttonBorderShape(.circle) // 이걸 해야지 원형으로 배경색 들어가짐
                            .tint(.blue)
//                            .disabled(isButtonDisabled)
                        }
                    }
            }
            .sheet(isPresented: $showGallery) {
                PolaroidGalleryView(selectedImage: $polaroidImage)
            }
        }
    }
    
    private func savePolaroid() {
        // 이미지 바이너리 데이터 포맷으로 압축 변환
        if let imageData = polaroidImage.jpegData(compressionQuality: 0.8) {
            print("폴라로이드 데이터 임시로 가짜 저장 성공")
            print("이미지 데이터 크기: \(imageData.count) bytes")
        }
    }
}

#Preview {
    PolaroidCreateView()
}
