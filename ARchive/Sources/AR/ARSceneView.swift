//
//  ARSceneView.swift
//  ARchive
//
//  Created by 김나영 on 5/29/26.
//

import SwiftUI
import RealityKit
import ARKit

// MARK: 메인 시작 화면
struct ARSceneView: View {
    @State private var showMesh: Bool = false
    
    var body: some View {
        ZStack {
            ARViewContainer(isMeshVisible: showMesh)
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    Spacer()
                    Button(action: {
                        withAnimation {
                            showMesh.toggle()
                        }
                    }) {
                        Text(showMesh ? "Mesh OFF" : "Mesh ON")
                            .font(.headline)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(showMesh ? Color.red.opacity(0.8) : Color.blue.opacity(0.8))
                            .foregroundColor(.white)
                            .cornerRadius(20)
                            .shadow(radius: 5)
                    }
                    .padding()
                }
                
                Spacer()
                
                if showMesh {
                    VStack(spacing: 20) {
                        VStack(spacing: 8) {
                            Image(systemName: "hand.tap")
                                .font(.system(size: 36))
                            Text("원하는 위치에\n드래그해주세요")
                                .font(.title3).bold()
                                .multilineTextAlignment(.center)
                        }
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
                        
                        StickyNoteThumbnailView()
                            .gesture(
                                DragGesture()
                                    .onChanged { value in
                                        // TODO: 드래그할 때 포스트잇이 손가락을 따라다니는 애니메이션
                                    }
                                    .onEnded { value in
                                        // TODO: 드래그가 끝나면 화면 좌표를 통해 AR 공간에 3D StickyNoteEntity를 생성
                                    }
                            )
                    }
                    .padding(.bottom, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
        }
    }
}

// MARK: AR 화면을 보여주는 뷰
struct ARMeshView: View {
    let showMesh: Bool
    
    var body: some View {
        ARViewContainer(isMeshVisible: showMesh)
            .ignoresSafeArea()
            .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    ARSceneView()
}
