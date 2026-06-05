//
//  ARSceneView.swift
//  ARchive
//
//  Created by 김나영 on 5/29/26.
//

import SwiftUI
import RealityKit
import ARKit
import SwiftData

struct ARSceneView: View {
    @Environment(\.modelContext) private var modelContext
    
    @State var viewModel = ARSceneViewModel()
    @State private var dragOffset: CGSize = .zero
    //test 용
    private let currentNickname = "euno"
    private let currentAuthorID = "user-123"
    private let currentSpaceID = UUID()
    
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
                            viewModel.selectedDestination = .postIt
                            viewModel.isMenuExpanded = false
                        }
                        .padding(.trailing)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        
                        CircleButton(systemName: "photo") {
//                            viewModel.selectedDestination = .polaroid
                            viewModel.isMenuExpanded = false
                            viewModel.showPhotoAlert = true
                        }
                        .padding(.trailing)
                        .transition(.move(edge: .top).combined(with: .opacity))
                    }
                    
                    Spacer()
                }
                
                // 포스트잇 배치하기
                if viewModel.isPostItReadyForPlacement, let postItData = viewModel.pendingPostItModel {
                    VStack(spacing: 20) {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "hand.tap")
                                .font(.system(size: 36))
                            Text("원하는 위치에\n드래그해주세요")
                                .font(.title3).bold()
                                .multilineTextAlignment(.center)
                        }
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
                        
                        PostItComponent(postItModel: postItData, isCompact: true)
                            .frame(width: 100)
                            .offset(dragOffset)
                            .gesture(
                                DragGesture(coordinateSpace: .global)
                                    .onChanged { value in
                                        dragOffset = value.translation
                                    }
                                    .onEnded { value in
                                        let isSuccess = viewModel.handleDragEnded(at: value.location)
                                        if !isSuccess {
                                            withAnimation(.spring()) {
                                                dragOffset = .zero
                                            }
                                        }
                                    }
                            )
                    }
                    .padding(.bottom, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                // 폴라로이드 배치하기
                if viewModel.isPolaroidReadyForPlacement, let polaroidData = viewModel.pendingPolaroidModel {
                    VStack(spacing: 20) {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "hand.tap")
                                .font(.system(size: 36))
                            Text("원하는 위치에\n드래그해주세요")
                                .font(.title3).bold()
                                .multilineTextAlignment(.center)
                        }
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.5), radius: 4, x: 0, y: 2)
                        
                        PolaroidComponent(polaroidModel: polaroidData, isCompact: true)
                            .frame(width: 100)
                            .offset(dragOffset)
                            .gesture(
                                DragGesture(coordinateSpace: .global)
                                    .onChanged { value in
                                        dragOffset = value.translation
                                    }
                                    .onEnded { value in
                                        let isSuccess = viewModel.handleDragEnded(at: value.location)
                                        if !isSuccess {
                                            withAnimation(.spring()) {
                                                dragOffset = .zero
                                            }
                                        }
                                    }
                            )
                    }
                    .padding(.bottom, 40)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .background (
                PhotoSelectionTrigger(isPresented: $viewModel.showPhotoAlert, selectedImage: $viewModel.selectedImage)
            )
            .navigationDestination(item: $viewModel.selectedDestination) { destination in
                switch destination {
                case .postIt:
                    PostItCreateView(isReadyForPlacement: $viewModel.isPostItReadyForPlacement, createdPostItModel: $viewModel.pendingPostItModel)
                case .polaroid:
                    PolaroidCreateView(initialImage: viewModel.selectedImage, isReadyForPlacement: $viewModel.isPolaroidReadyForPlacement, createdPolaroidModel: $viewModel.pendingPolaroidModel)
                }
            }
            .navigationBarHidden(true)
            
            .onChange(of: viewModel.selectedImage) { oldValue, newValue in
                if viewModel.selectedImage.size != .zero {
                    viewModel.selectedDestination = .polaroid
                }
            }
            
            .alert("선택된 위치에 부착하시겠습니까?", isPresented: $viewModel.showConfirmAlert) {
                Button("취소", role: .cancel) {
                    withAnimation(.spring()) { dragOffset = .zero }
                    viewModel.cancelPlacement()
                }
                
                Button("확인") {
                    withAnimation(.spring()) { dragOffset = .zero }
                    viewModel.confirmPlacement(
                        nickName: currentNickname,
                        authorID: currentAuthorID,
                        spaceID: currentSpaceID,
                        context: modelContext
                    )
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
