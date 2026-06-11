//
//  PostItCreateView.swift
//  ARchive
//
//  Created by JENNA on 5/29/26.
//

import SwiftUI

struct PostItCreateView: View {
    
    @StateObject private var viewModel = PostItCreateViewModel()
    @FocusState private var isFocused: Bool
    @Binding var isReadyForPlacement: Bool
    @Binding var createdPostItModel: PostItModel?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                
                ZStack(alignment: .topLeading) {
                    PostItComponent(
                        postItModel: PostItModel(
                                    text: "",
                                    authorName: viewModel.currentPostItModel.authorName,
                                    dateString: viewModel.currentPostItModel.dateString,
                                    colorName: viewModel.currentPostItModel.colorName
                                )
                    )
                    .frame(width: 300)
                    
                    ZStack(alignment: .topLeading) {
                        if viewModel.contentText.isEmpty {
                            Text("내용을 입력하세요")
                                .font(Font.custom("SFProText-semibold", size: 20))
                                .foregroundStyle(viewModel.selectedColor.textColor.opacity(0.5))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 8)
                        }
                        
                        TextEditor(text: $viewModel.contentText)
                            .scrollContentBackground(.hidden)
                            .font(Font.custom("SFProText-semibold", size: 20))
                            .foregroundStyle(viewModel.selectedColor.textColor)
                            .focused($isFocused)
                    }
                    .padding(24)
                    .frame(width: 300, height: 230)
                }
                
                Spacer()
            }
            // 상단 툴바
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        /*//TODO: CloudKit 저장 함수 연결
                        viewModel.savePostIt(
                            anchorID: UUID(),
                            authorID: "User_123",
                            spaceID: UUID()
                        )*/
                        print("포스트잇 저장하기")
                        isFocused = false
                        createdPostItModel = viewModel.currentPostItModel
                        isReadyForPlacement = true
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle) // 이걸 해야지 원형으로 배경색 들어가짐
                    .tint(.blue)
                    .disabled(viewModel.isButtonDisabled)
                }
            }
            
            //하단 키보드 툴바
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    HStack (spacing: 20){
                        ForEach(PostItColor.allCases) { postItColor in
                            Button {
                                viewModel.selectedColor = postItColor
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
                .sharedBackgroundVisibility(.hidden)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.blackBg.ignoresSafeArea())
            .onAppear {
                isFocused = true
            }
        }
    }
}

#Preview {
//    PostItCreateView()
}
