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
    
    enum PostItColor: String, CaseIterable, Identifiable {
        case yellow
        case pink
        case mint
        case sky
        
        var id: String { self.rawValue } // yellow를 고유 id처럼 사용 가능함.
        
        // 포스트잇 배경색
        var color: Color {
            switch self {
            case .yellow: return Color(red: 1.0, green: 0.95, blue: 0.6)
            case .pink: return Color(red: 1.0, green: 0.85, blue: 0.88)
            case .mint: return Color(red: 0.8, green: 0.96, blue: 0.89)
            case .sky: return Color(red: 0.82, green: 0.92, blue: 0.98)
            }
        }
        
        // 포스트잇 텍스트색
        var textColor: Color {
            switch self {
            case .yellow: return .black
            case .pink: return .black
            case .mint: return .black
            case .sky: return .black
            }
        }
    }
   
    var isButtonDisabled: Bool {
        contentText.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            PostIt(contentText: $contentText, backgroundColor: selectedColor.color, textColor: selectedColor.textColor)
            
                // 상단 툴바
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            print("포스트잇 저장하기")
                            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        } label: {
                            Image(systemName: "checkmark")
                        }
                        .buttonStyle(.borderedProminent)
                        .buttonBorderShape(.circle) // 이걸 해야지 원형으로 배경색 들어가짐
                        .tint(.blue)
                        .disabled(isButtonDisabled)
                    }
                }
            
            //하단 툴바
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
        }
    }
}

#Preview {
    PostItCreateView()
}
