//
//  OnboardingChip.swift
//  ARchive
//
//  Created by 조원경 on 6/6/26.
//

import SwiftUI

struct OnboardingChip: View {
    let text: String
    var textColor: Color = .white
    
    var body: some View {
        Text(text)
            .font(.SFProText.semibold.font(size: 18))
            .foregroundStyle(textColor)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.14))
            )
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        
        OnboardingChip(text: "추억하기", textColor: .white)
    }
}
