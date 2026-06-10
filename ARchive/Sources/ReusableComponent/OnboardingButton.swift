//
//  OnboardingButton.swift
//  ARchive
//
//  Created by 조원경 on 6/6/26.
//

import SwiftUI

struct OnboardingButton: View {
    let buttonText: String
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(buttonText)
                .font(.SFProText.bold.font(size: 22))
                .foregroundStyle(.blackBg)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(
                    Capsule()
                        .fill(.softWhite)
                )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        
        OnboardingButton(buttonText: "안녕하세요") {
            
        }
    }
}
