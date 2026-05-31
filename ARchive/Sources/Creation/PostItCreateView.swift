//
//  PostItCreateView.swift
//  ARchive
//
//  Created by JENNA on 5/29/26.
//

import SwiftUI

struct PostItCreateView: View {
    
    @State private var contentText: String = ""
    @State private var selectedColor: Color = Color(red: 1.0, green: 0.95, blue: 0.6)
    
    let presetColors: [Color] = [
            Color(red: 1.0, green: 0.95, blue: 0.6),  // 노랑
            Color(red: 1.0, green: 0.85, blue: 0.88), // 분홍
            Color(red: 0.8, green: 0.96, blue: 0.89), // 민트
            Color(red: 0.82, green: 0.92, blue: 0.98) // 하늘
    ]
   
    var isButtonDisabled: Bool {
        contentText.isEmpty
    }
    
    var body: some View {
        NavigationStack {
            PostIt(contentText: $contentText, backgroundColor: selectedColor)
            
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
                        ForEach(presetColors, id: \.self) { color in
                            Button {
                                selectedColor = color
                            } label: {
                                Circle()
                                    .fill(color)
                                    .frame(width: 28, height: 28)
                            }
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    PostItCreateView()
}
