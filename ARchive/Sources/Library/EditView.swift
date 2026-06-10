//
//  EditView.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/3/26.
//

//사진, 포스트잇 공통 에딧뷰

import SwiftUI
import SwiftData

struct EditView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var isEditing = false
    @State private var editableText: String
    @FocusState private var isInputActive: Bool
    @Binding var toEditView: Bool
    let record: ARRecordModel
    
    // 부모뷰의 네임스페이스를 전달받는 변수
    var animation: Namespace.ID
    
    // TODO: - SwiftData ARRecordModel을 직접 수정하기 위한 초기화
    init(toEditView: Binding<Bool>, record: ARRecordModel, animation: Namespace.ID) {
        self._toEditView = toEditView
        self.record = record
        self.animation = animation
        self._editableText = State(initialValue: Self.postItText(from: record))
    }
    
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
                        .fill(postItColor.color)
                        //.matchedGeometryEffect(id: "postit", in: animation)
                        .shadow(radius: 20)
                        .onTapGesture {
                            isEditing = true
                            isInputActive = true
                        }
                    if isEditing {
                        TextEditor(text: $editableText)
                            .font(.title2.bold())
                            .foregroundColor(.black)
                            .padding(20)
                            .scrollContentBackground(.hidden)
                            .focused($isInputActive)
                    } else {
                        Text(editableText)
                            .font(.title2.bold())
                            .foregroundColor(.black)
                            .padding(28)
                    }
                }
                .frame(width: 320, height: 350)
                .animation(.spring(response: 0.5,dampingFraction: 0.8, blendDuration: 0), value: isInputActive)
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
                        .font(.title3)
                        .foregroundStyle(.white)
                }
                Spacer()
                // 우측 버튼들
                if isEditing {
                    Button("완료") {
                        saveEditedPostIt()
                        isEditing = false
                        isInputActive = false
                    }
                    .font(.title3)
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
            toEditView = false //큰 포스트잇 화면 해제
        }
    }
    
    // TODO: - ARRecordModel에서 PostIt text 추출
    private static func postItText(from record: ARRecordModel) -> String {
        guard let content = record.content else { return "" }
        
        switch content {
        case .postIt(let text, _):
            return text
        case .polaroid:
            // TODO: Polaroid
            return ""
        }
    }
    
    // TODO: - ARRecordModel에서 PostIt color 가져오기
    private var postItColor: PostItColor {
        guard let content = record.content else { return .yellow }
        
        switch content {
        case .postIt(_, let colorHex):
            return PostItColor(rawValue: colorHex) ?? .yellow
        case .polaroid:
            // TODO: Polaroid
            return .yellow
        }
    }
    
    // TODO: - 수정한 내용을 SwiftData에 저장
    private func saveEditedPostIt() {
        record.content = .postIt(text: editableText, colorHex: postItColor.rawValue)
        record.updatedAt = Date()
        DataManager.shared.save(context: modelContext)
        print("[Library] PostIt 수정 저장 완료 recordID: \(record.id)")
    }
}
