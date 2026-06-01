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
    @State private var dragOffset: CGSize = .zero
    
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
                            .offset(dragOffset)
                            .gesture(
                                DragGesture(coordinateSpace: .global)
                                    .onChanged { value in
                                        dragOffset = value.translation
                                    }
                                    .onEnded { value in
                                        // 1. 드래그 끝: 화면에서 손을 뗀 글로벌 좌표(CGPoint)
                                        let dropLocation = value.location
                                        
                                        // 2. AR 매니저에게 해당 좌표에 객체를 붙이라고 명령
                                        ARManager.shared.placePostIt(at: dropLocation)
                                        
                                        withAnimation(.spring()) {
                                            dragOffset = .zero
                                        }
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
