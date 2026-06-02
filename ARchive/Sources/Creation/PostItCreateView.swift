//
//  PostItCreateView.swift
//  ARchive
//
//  Created by JENNA on 5/29/26.
//

import SwiftUI

struct PostItCreateView: View {
    
    @State private var contentText: String = ""
    @State private var selectedColor: PostItColor = .yellow
    
    @FocusState private var isFocused: Bool
    
    enum PostItColor: String, CaseIterable, Identifiable {
        case yellow
        case red
        case black
        case blue
        case white
        
        var id: String { self.rawValue } // yellow를 고유 id처럼 사용 가능함.
        
        // 포스트잇 배경색
        var color: Color {
            switch self {
            case .yellow: return Color(red: 1, green: 0.93, blue: 0.18)
            case .red: return Color(red: 1, green: 0.55, blue: 0.55)
            case .blue: return Color(red: 0.3, green: 0.67, blue: 1)
            case .white: return Color(red: 0.98, green: 0.98, blue: 0.98)
            case .black: return Color(red: 0.08, green: 0.08, blue: 0.08)
            }
        }
        
        // 포스트잇 텍스트색
        var textColor: Color {
            switch self {
            case .yellow: return Color(red: 0.52, green: 0.4, blue: 0)
            case .red: return Color(red: 0.54, green: 0, blue: 0)
            case .blue: return Color(red: 0, green: 0.24, blue: 0.44)
            case .black: return Color(red: 0.98, green: 0.98, blue: 0.98)
            case .white: return Color(red: 0.07, green: 0.07, blue: 0.07)
            }
        }
    }
    
    var isButtonDisabled: Bool {
        contentText.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                
                ZStack(alignment: .topLeading) {
                    PostItComponent(
                        text: "",
                        authorName: "제나낭", // TODO: 로그인 유저 연동/
                        dateString: "26.06.02(화)", // TODO: 시스템 날짜 연동
                        backgroundColor: selectedColor.color,
                        textColor: selectedColor.textColor
                    )
                    
                    ZStack(alignment: .topLeading) {
                        if contentText.isEmpty {
                            Text("내용을 입력하세요")
                                .font(Font.custom("SFProText-semibold", size: 20))
                                .foregroundStyle(selectedColor.textColor.opacity(0.5))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 8)
                        }
                        
                        TextEditor(text: $contentText)
                            .scrollContentBackground(.hidden)
                            .font(Font.custom("SFProText-semibold", size: 20))
                            .foregroundStyle(selectedColor.textColor)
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
                        // TODO: CloudKit 저장 함수 연결
                        savePostIt()
                        print("포스트잇 저장하기")
                        isFocused = false
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle) // 이걸 해야지 원형으로 배경색 들어가짐
                    .tint(.blue)
                    .disabled(isButtonDisabled)
                }
            }
            
            //하단 키보드 툴바
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    HStack (spacing: 20){
                        ForEach(PostItColor.allCases) { postItColor in
                            Button {
                                selectedColor = postItColor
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
            .onAppear {
                isFocused = true
            }
        }
    }
    
    // TODO: 임시 CloudKit 저장 함수
    private func savePostIt() {
        print("임시 포스트잇 데이터 저장 완료 이거 가짜 저장임")
    }
}

#Preview {
    PostItCreateView()
}
