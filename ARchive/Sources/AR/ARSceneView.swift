//
//  ARSceneView.swift
//  ARchive
//
//  Created by 김나영 on 5/29/26.
//

import SwiftUI
import RealityKit
import ARKit

struct ARSceneView: View {
    @State private var showMesh: Bool = false
    @State private var dragOffset: CGSize = .zero
    
    @State private var showConfirmAlert: Bool = false
    @State private var pendingTransform: simd_float4x4? = nil
    
    var body: some View {
        NavigationStack {
            ZStack {
                ARViewContainer(isMeshVisible: showMesh)
                    .ignoresSafeArea()
                
                VStack {
                    HStack {
                        Spacer()
                        
                        NavigationLink(destination: ContentView()) {
    //                        ContentView()
    //                    } label: {
                            Text("+")
                                .padding()
                                .background(Color.yellow)
                                .foregroundColor(.black)
                                .cornerRadius(10)
                        }
    //                    Button(action: {
    //                        NavigationLink {
    //                            ContentView()
    //                        } label: {
    //                            Text("􀅼")
    //                                .padding()
    //                                .background(Color.yellow)
    //                                .foregroundColor(.black)
    //                                .cornerRadius(10)
    //                        }
    //                    }) {
    //                        Text("􀅼")
    //                    }
                        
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
                                            if let transform = ARManager.shared.getTransform(at: value.location) {
                                                pendingTransform = transform
                                                ARManager.shared.pauseSession()
                                                showConfirmAlert = true
                                            } else {
                                                print("실패: 평면을 찾지 못함")
                                            }
                                            showConfirmAlert = true
                                        }
                                )
                        }
                        .padding(.bottom, 40)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .navigationBarHidden(true)
            .alert("선택된 위치에 부착하시겠습니까?", isPresented: $showConfirmAlert) {
                Button("취소", role: .cancel) {
                    withAnimation(.spring()) {
                        dragOffset = .zero
                    }
                    pendingTransform = nil
                    ARManager.shared.resumeSession()
                }
                
                Button("확인") {
                    withAnimation(.spring()) {
                        dragOffset = .zero
                    }
                    if let transform = pendingTransform {
                        ARManager.shared.placePostIt(at: transform)
                    }
                    pendingTransform = nil
                    ARManager.shared.resumeSession()
                }
                .foregroundStyle(.primary)
                
            } message: {
                Text("위치는 한 번 설정된 이후 수정할 수 없습니다.")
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
