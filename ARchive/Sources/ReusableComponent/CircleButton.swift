//
//  CircleButton.swift
//  ARchive
//
//  Created by 김나영 on 6/3/26.
//

import SwiftUI

struct CircleButton: View {
    let systemName: String
    var action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 20, weight: .medium))
            
                .contentTransition(.symbolEffect(.replace))
                .foregroundStyle(.primary)
                .frame(width: 48, height: 48)
                .contentShape(Circle())
                .glassEffect(.regular, in: Circle())
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CircleButton(systemName: "plus") {
        
    }
}
