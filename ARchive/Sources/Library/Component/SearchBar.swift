//
//  SearchBar.swift
//  ARchive
//
//  Created by Jeong Eunho on 6/3/26.
//

import SwiftUI

struct SearchBar: View{
    @Binding var searchText: String
    var body: some View{
        HStack(spacing:10){
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.gray)
                .accessibilityHidden(true)
            TextField("search anything", text:$searchText)
                .submitLabel(.search)
                .disableAutocorrection(true)
                
            if !searchText.isEmpty{
                Button{
                    searchText = ""
                }label:{
                    Image (systemName: "xmark.circle.fill")
                        .foregroundStyle(.gray)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("검색어 지우기")
            }
        }
        .padding(.horizontal,12)
        .frame(height:44)
        .background{
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(.gray.opacity(0.5))
        }
    }
}
