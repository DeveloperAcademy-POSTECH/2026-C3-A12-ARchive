//
//  ElementCreateView.swift
//  ARchive
//
//  Created by 김나영 on 6/5/26.
//

import SwiftUI

struct ElementCreateView: View {
    // 🌟 1. 어떤 모드인지 외부에서 주입받습니다.
    let mode: CreateMode
    let initialImage: UIImage? // 폴라로이드용 (옵셔널)
    
    @Binding var isReadyForPlacement: Bool
    @Environment(\.dismiss) var dismiss
    
    // 🌟 2. 뷰모델 두 개를 모두 선언해 둡니다. (메모리 낭비가 크지 않으므로 괜찮습니다)
    @StateObject private var postItVM = PostItCreateViewModel()
    @StateObject private var polaroidVM = PolaroidCreateViewModel()
    
    @FocusState private var isFocused: Bool
    @State private var showInternalAlert = false
    
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                
                // 🌟 3. 모드에 따라 내부 컨텐츠만 분기 처리합니다.
                if mode == .postIt {
                    postItContentView
                } else {
                    polaroidContentView
                }
                
                Spacer()
            }
            // 🌟 4. 공통 상단 툴바 (저장 버튼)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        handleSaveAction() // 모드에 맞는 저장 로직 실행
                        isFocused = false
                        isReadyForPlacement = true
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle)
                    .tint(.blue)
                    .disabled(mode == .postIt ? postItVM.isButtonDisabled : polaroidVM.isButtonDisabled)
                }
            }
            // 🌟 5. 포스트잇 전용 하단 툴바 (색상 선택)
            .toolbar {
                if mode == .postIt {
                    ToolbarItemGroup(placement: .keyboard) {
                        HStack (spacing: 20){
                            ForEach(PostItColor.allCases) { postItColor in
                                Button {
                                    postItVM.selectedColor = postItColor
                                } label: {
                                    Circle()
                                        .fill(postItColor.color)
                                        .frame(width: 28, height: 28)
                                }
                            }
                        }
                        .padding(4)
                        .background(.bar.opacity(0.5), in: .capsule)
                        .glassEffect()
                        .shadow(color: .black.opacity(0.2), radius: 20, y: 2)
                        .padding(.bottom, 20)
                    }
                }
            }
            // 🌟 6. 뷰 진입 및 배경 설정
            .onAppear {
                if mode == .postIt {
                    isFocused = true
                } else if mode == .polaroid, let img = initialImage, polaroidVM.polaroidImage == UIImage() {
                    polaroidVM.polaroidImage = img
                }
            }
            .background(
                Group {
                    if mode == .polaroid {
                        PhotoSelectionTrigger(isPresented: $showInternalAlert, selectedImage: $polaroidVM.polaroidImage)
                    }
                }
            )
        }
    }
    
    // MARK: - 저장 로직 분기
    private func handleSaveAction() {
        if mode == .postIt {
            postItVM.savePostIt(anchorID: UUID(), authorID: "User_123", spaceID: UUID())
            print("포스트잇 저장하기")
        } else {
            polaroidVM.savePolaroidToCloudKit(anchorID: UUID(), authorID: "User_Jenna", spaceID: UUID())
            print("폴라로이드 저장하기")
        }
    }
    
    // MARK: - 포스트잇 전용 UI
    private var postItContentView: some View {
        ZStack(alignment: .topLeading) {
            PostItComponent(
                postItModel: PostItModel(
                    text: "",
                    authorName: postItVM.currentPostItModel.authorName,
                    dateString: postItVM.currentPostItModel.dateString,
                    colorName: postItVM.currentPostItModel.colorName
                )
            )
            .frame(width: 300)
            
            ZStack(alignment: .topLeading) {
                if postItVM.contentText.isEmpty {
                    Text("내용을 입력하세요")
                        .font(Font.custom("SFProText-semibold", size: 20))
                        .foregroundStyle(postItVM.selectedColor.textColor.opacity(0.5))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 8)
                }
                
                TextEditor(text: $postItVM.contentText)
                    .scrollContentBackground(.hidden)
                    .font(Font.custom("SFProText-semibold", size: 20))
                    .foregroundStyle(postItVM.selectedColor.textColor)
                    .focused($isFocused)
            }
            .padding(24)
            .frame(width: 300, height: 230)
        }
    }
    
    // MARK: - 폴라로이드 전용 UI
    private var polaroidContentView: some View {
        ZStack (alignment: .top) {
            PolaroidComponent(
                polaroidModel: PolaroidModel(
                    text: "",
                    authorName: polaroidVM.currentPolaroidModel.authorName,
                    dateString: polaroidVM.currentPolaroidModel.dateString,
                    image: polaroidVM.currentPolaroidModel.image
                )
            )
            
            VStack {
                Rectangle()
                    .foregroundStyle(.clear)
                    .frame(width: 260, height: 260)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        showInternalAlert = true
                    }
                    .padding(.top, 45)
                
                Spacer()
                
                TextField("내용을 입력하세요", text: $polaroidVM.inputText)
                    .font(Font.custom("SFProText-semibold", size: 20))
                    .foregroundColor(.black)
                    .frame(width: 250, alignment: .leading)
                    .onChange(of: polaroidVM.inputText) { oldValue, newValue in
                        if newValue.count > polaroidVM.maxCharacterLimit {
                            polaroidVM.inputText = String(newValue.prefix(polaroidVM.maxCharacterLimit))
                        }
                    }
                
                Spacer()
                
                Text("\(polaroidVM.inputText.count)/\(polaroidVM.maxCharacterLimit)")
                    .font(Font.custom("SFProText-regular", size: 11))
                    .foregroundStyle(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.4))
                    .frame(width: 250, alignment: .trailing)
                    .padding(.bottom, 16)
            }
            .frame(width: 300, height: 420)
        }
    }
}

//#Preview {
//    @StateObject var postItVM = PostItCreateViewModel()
//    @StateObject var polaroidVM = PolaroidCreateViewModel()
//    ElementCreateView(mode: .postIt, initialImage: UIImage(named: "sampleImage"), isReadyForPlacement: $postItVM.isReadyForPlacement)
//}
