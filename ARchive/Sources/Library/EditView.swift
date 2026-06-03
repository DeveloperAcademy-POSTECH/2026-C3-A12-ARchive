//
//  EditView.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/3/26.
//

import SwiftUI

struct EditPostItView: View {
    @State private var isEditing = false
    @FocusState private var isInputActive: Bool
    @Binding var isBigPostIt: Bool
    @Binding var text: String
    var postColor: Color
    
    // 부모뷰의 네임스페이스를 전달받는 변수
    var animation: Namespace.ID
    
    var body: some View {
        ZStack(alignment: .top) {
            //배경 레이어
            Color.black
                .ignoresSafeArea()
                //ontapgesture 제거 (넣을까?_물어보기)
            
            //포스트잇 본문 레이어
            VStack(spacing: 0) {
                Spacer()
                
                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(postColor)
                        .matchedGeometryEffect(id: "postIt", in: animation)
                        .shadow(radius: 20)
                        .onTapGesture {
                            isEditing = true
                            isInputActive = true
                        }
                    
                    if isEditing {
                        TextEditor(text: $text)
                            .font(.title2.bold())
                            .foregroundColor(.black)
                            .padding(20)
                            .scrollContentBackground(.hidden)
                            .focused($isInputActive)
                    } else {
                        Text(text)
                            .font(.title2.bold())
                            .foregroundColor(.black)
                            .padding(28)
                    }
                }
                .frame(width: 320, height: 350)
                //.offset(y: isInputActive ? -50 : 0)
                .animation(.spring(), value: isInputActive)
                Spacer()
            }
            HStack {
                // 뒤로가기 버튼
                Button(action: { closeView() }) {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.circle)
                .tint(.gray)
                
                Spacer()
                
                // 타이틀
                VStack {
                    Text("기록수정")
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                
                Spacer()
                
                // 우측 버튼들
                if isEditing {
                    Button("완료") {
                        isEditing = false
                        isInputActive = false
                    }
                    .font(.headline)
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .buttonBorderShape(.capsule)
                } else {
                    Menu {
                        Button {
                            isEditing = true
                            isInputActive = true
                        } label: {
                            Label("수정하기", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            // 삭제 로직
                            closeView()
                        } label: {
                            Label("삭제하기", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.body.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.circle)
                    .tint(.gray)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .zIndex(1)
            
        }
    }
    
    private func closeView() {
        isEditing = false //편집모드 해제
        isInputActive = false //키보드 해제
        withAnimation(.spring(response: 0.8, dampingFraction: 0.5, blendDuration: 0)) {
            isBigPostIt = false //큰 포스트잇 화면 해제
        }
    }
}


struct EditPhotoView: View {
    var body: some View {
        Text("EditPhotoView")
    }
}
