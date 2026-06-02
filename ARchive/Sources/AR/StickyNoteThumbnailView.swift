//
//  StickyNoteThumbnailView.swift
//  ARchive
//
//  Created by 김나영 on 5/31/26.
//


import SwiftUI

struct StickyNoteThumbnailView: View {
    var body: some View {
        ZStack {
            Rectangle()
                .fill(Color(red: 1.0, green: 0.9, blue: 0.4))
                .frame(width: 120, height: 120)
                .shadow(color: .black.opacity(0.2), radius: 8, x: 2, y: 5)
            
            Text("포스트잇")
                .font(.subheadline)
                .foregroundColor(.black.opacity(0.4))
        }
    }
}
