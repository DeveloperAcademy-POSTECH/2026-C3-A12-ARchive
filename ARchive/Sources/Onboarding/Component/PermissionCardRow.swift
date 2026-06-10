//
//  PermissionCardRow.swift
//  ARchive
//
//  Created by JENNA on 6/8/26.
//

import SwiftUI

struct PermissionCardRow: View {
    let systemIconName: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .center, spacing: 20) {
            Image(systemName: systemIconName)
                .font(.system(size: 36))
                .foregroundColor(.white)
                .frame(width: 44, alignment: .center)
            
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(Font.custom("SFProText-bold", size: 20))
                    .foregroundStyle(.white)
                Text(description)
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.leading)
                    .font(Font.custom("SFProText-medium", size: 14))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
//            Spacer()
        }
        .padding(.horizontal, 17)
        .padding(.vertical, 20)
        .frame(maxWidth: .infinity)
        .background(Color.white.opacity(0.06))
        .cornerRadius(12)
    }
}
