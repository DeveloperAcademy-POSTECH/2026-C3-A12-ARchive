//
//  ContentView.swift
//  ARchive
//
//  Created by 김나영 on 5/28/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack {
                // 포스트잇 생성
                NavigationLink {
                    PostItCreateView()
                } label: {
                    Text("PostIt 생성")
                        .padding()
                        .background(Color.yellow)
                        .foregroundColor(.black)
                        .cornerRadius(10)
                }
                
                // 폴라로이드 생성
                NavigationLink {
                    PolaroidCreateView()
                } label: {
                    Text("Polaroid 생성")
                        .padding()
                        .background(Color.yellow)
                        .foregroundColor(.black)
                        .cornerRadius(10)
                }
            }
            .padding()
        }
    }
}

#Preview {
    ContentView()
}
