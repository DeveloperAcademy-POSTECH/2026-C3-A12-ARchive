//
//  ContentView.swift
//  ARchive
//
//  Created by 김나영 on 5/28/26.
//

import SwiftUI

struct ContentView: View {
    @State private var showPhotoAlert = false
    @State private var selectedImage = UIImage()
    @State private var navigateToCreateView = false
    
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
//                NavigationLink {
//                    PolaroidCreateView()
//                } label: {
//                    Text("Polaroid 생성")
//                        .padding()
//                        .background(Color.yellow)
//                        .foregroundColor(.black)
//                        .cornerRadius(10)
//                }
                Button {
                    showPhotoAlert = true
                } label: {
                    Text("Polaroid 생성")
                        .padding()
                        .background(Color.yellow)
                        .foregroundStyle(.black)
                        .cornerRadius(10)
                }
            }
            .padding()
            .background(
                PhotoSelectionTrigger(isPresented: $showPhotoAlert, selectedImage: $selectedImage)
            )
            .navigationDestination(isPresented: $navigateToCreateView) {
                PolaroidCreateView(initialImage: selectedImage)
            }
            .onChange(of: selectedImage) { oldValue, newValue in
                if newValue != UIImage() {
                    navigateToCreateView = true
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
