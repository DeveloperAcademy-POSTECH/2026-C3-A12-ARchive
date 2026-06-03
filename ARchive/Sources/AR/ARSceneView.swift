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
    @State var viewModel = ARSceneViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                ARViewContainer(isMeshVisible: viewModel.showMesh)
                    .ignoresSafeArea()
                
                VStack(alignment: .trailing, spacing: 12) {
                    HStack {
                        Spacer()
                        CircleButton(systemName: "line.3.horizontal.decrease") {
                            // TODO: 필터링 로직
                        }
                        .padding(.trailing, 4)
                        
                        CircleButton(systemName: viewModel.isMenuExpanded ? "xmark" : "plus") {
                            viewModel.toggleMenu()
                        }
                        .padding(.trailing)
                    }
                    
                    if viewModel.isMenuExpanded {
                        CircleButton(systemName: "text.rectangle") {
//                            viewModel.isShowingContentView = true
                            viewModel.selectedDestination = .postIt
                            viewModel.isMenuExpanded = false
                        }
                        .padding(.trailing)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        
                        CircleButton(systemName: "photo") {
                            viewModel.selectedDestination = .polaroid
                            viewModel.isMenuExpanded = false
                        }
                        .padding(.trailing)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    
                    Spacer()
                    
                    Button(action: {
                        viewModel.toggleMesh()
                    }) {
                        Text(viewModel.showMesh ? "Mesh OFF" : "Mesh ON")
                            .font(.headline)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 10)
                            .background(viewModel.showMesh ? Color.red.opacity(0.8) : Color.blue.opacity(0.8))
                            .foregroundColor(.white)
                            .cornerRadius(20)
                            .shadow(radius: 5)
                    }
                    
                    if viewModel.showMesh {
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
                                .offset(viewModel.dragOffset)
                                .gesture(
                                    DragGesture(coordinateSpace: .global)
                                        .onChanged { value in
                                            viewModel.dragOffset = value.translation
                                        }
                                        .onEnded { value in
                                            viewModel.handleDragEnded(at: value.location)
                                        }
                                )
                        }
                        .padding(.bottom, 40)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
            }
            .navigationDestination(item: $viewModel.selectedDestination) { destination in
                switch destination {
                case .postIt:
                    PostItCreateView()
                case .polaroid:
                    PolaroidCreateView()
                }
            }
            .navigationBarHidden(true)
            
            .alert("선택된 위치에 부착하시겠습니까?", isPresented: $viewModel.showConfirmAlert) {
                Button("취소", role: .cancel) {
                    viewModel.cancelPlacement()
                }
                
                Button("확인") {
                    viewModel.confirmPlacement()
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
