//
//  EditView.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/3/26.
//

// 사진, 포스트잇 공통 에딧뷰

import SwiftUI
import SwiftData

struct EditView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var isEditing = false
    @State private var editableText: String
    @FocusState private var isInputActive: Bool
    @Binding var toEditView: Bool
    let record: ARRecordModel
    // TODO: - ARRecord 삭제 후 Library 목록을 다시 불러오기 위한 콜백
    let onDelete: () -> Void
    
    // TODO: - 현재 EditView에서 matchedGeometryEffect를 사용하지 않아 Namespace 변수 주석처리
    // var animation: Namespace.ID
    
    init(toEditView: Binding<Bool>, record: ARRecordModel, onDelete: @escaping () -> Void = {}) {
        self._toEditView = toEditView
        self.record = record
        self.onDelete = onDelete
        // TODO: - 현재 EditView에서 animation Namespace를 사용하지 않아 할당 코드 주석처리
        // self.animation = animation
        // ✨ 포스트잇/폴라로이드 구분 없이 텍스트 추출해서 초기화
        self._editableText = State(initialValue: Self.extractText(from: record))
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            // 배경 레이어
            Color.black
                .ignoresSafeArea()
            
            // 본문 레이어
            VStack(spacing: 0) {
                Spacer()
                
                ZStack(alignment: .top) {
                    // ✨ 1. 데이터 타입에 맞춰 배경 깔아주기
                    if let image = polaroidImage {
                        // 사진일 경우
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 320, height: 350)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .shadow(radius: 20)
                            // 사진 위에서 텍스트가 잘 보이도록 살짝 어두운 필터 추가
                            .overlay { RoundedRectangle(cornerRadius: 20).fill(Color.black.opacity(0.3)) }
                            .onTapGesture {
                                isEditing = true
                                isInputActive = true
                            }
                    } else {
                        // 포스트잇일 경우
                        RoundedRectangle(cornerRadius: 20)
                            .fill(postItColor.color)
                            .shadow(radius: 20)
                            .onTapGesture {
                                isEditing = true
                                isInputActive = true
                            }
                    }
                    
                    // ✨ 2. 텍스트 에디터 (사진은 흰 글씨, 포스트잇은 검은 글씨)
                    let textColor: Color = polaroidImage != nil ? .white : .black
                    
                    if isEditing {
                        TextEditor(text: $editableText)
                            .font(.title2.bold())
                            .foregroundColor(textColor)
                            // TODO: - EditView 텍스트 입력이 카드의 왼쪽 위에서 시작되도록 전체 영역 사용
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .multilineTextAlignment(.leading)
                            .padding(20)
                            .scrollContentBackground(.hidden)
                            .focused($isInputActive)
                    } else {
                        Text(editableText)
                            .font(.title2.bold())
                            .foregroundColor(textColor)
                            // TODO: - EditView 텍스트 표시가 가운데가 아니라 왼쪽 위에서 시작되도록 정렬
                            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                            .multilineTextAlignment(.leading)
                            .padding(28)
                    }
                }
                .frame(width: 320, height: 350)
                .animation(.spring(response: 0.5, dampingFraction: 0.8, blendDuration: 0), value: isInputActive)
                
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
                        saveEditedRecord() // ✨ 공통 저장 함수 호출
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
                            // TODO: - Library에서만 숨기지 않고 SwiftData의 ARRecordModel 자체를 삭제
                            deleteRecord()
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
        isEditing = false // 편집모드 해제
        isInputActive = false // 키보드 해제
        withAnimation(.spring(response: 0.8, dampingFraction: 0.5, blendDuration: 0)) {
            toEditView = false // 큰 포스트잇 화면 해제
        }
    }
    
    // ✨ 공통: ARRecordModel에서 텍스트 추출
    private static func extractText(from record: ARRecordModel) -> String {
        guard let content = record.content else { return "" }
        switch content {
        case .postIt(let text, _):
            return text
        case .polaroid(let text, _):
            return text
        }
    }
    
    // 포스트잇 색상 추출
    private var postItColor: PostItColor {
        guard let content = record.content else { return .yellow }
        if case .postIt(_, let colorHex) = content {
            return PostItColor(rawValue: colorHex) ?? .yellow
        }
        return .yellow
    }
    
    // ✨ 폴라로이드 이미지 추출
    private var polaroidImage: UIImage? {
        guard let content = record.content else { return nil }
        if case .polaroid(_, let imageData) = content {
            return UIImage(data: imageData)
        }
        return nil
    }
    
    // ✨ 공통: 수정한 내용을 SwiftData에 타입 유지하며 저장
    private func saveEditedRecord() {
        guard let content = record.content else { return }
        
        switch content {
        case .postIt(_, let colorHex):
            record.content = .postIt(text: editableText, colorHex: colorHex)
        case .polaroid(_, let imageData):
            record.content = .polaroid(text: editableText, imageData: imageData)
        }
        
        record.updatedAt = Date()
        DataManager.shared.save(context: modelContext)
        print("[Library] 기록 수정 저장 완료 recordID: \(record.id)")
    }
    
    // TODO: - 선택한 기록을 SwiftData에서 삭제하고 Library 목록 갱신
    private func deleteRecord() {
        DataManager.shared.deleteARRecord(record, context: modelContext)
        onDelete()
        closeView()
    }
}
