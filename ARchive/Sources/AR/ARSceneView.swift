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
    @State private var multipeerManager = MultipeerManager.shared
    
    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.isARSpaceReady {
                    ARViewContainer(
                        isMeshVisible: viewModel.showMesh,
                        // TODO: - 현재 ARSpaceModel 변경 시 ARViewContainer가 같은 공간 기준으로 세션을 갱신하도록 spaceID 전달
                        spaceID: viewModel.spaceID,
                        worldMapData: viewModel.currentSpace?.worldData,
                        postItRecords: viewModel.restoredPostItRecords
                    )
                        .ignoresSafeArea()
                } else {
                    // ARSpaceModel 준비 전에는 ARSession을 시작하지 않아 불필요한 세션 재시작 방지
                    Color.black
                        .ignoresSafeArea()
                }
                
                if viewModel.isPostItReadyForPlacement || viewModel.isPolaroidReadyForPlacement {
                    VStack {
                        HStack {
                            CircleButton(systemName: "chevron.left") {
                                withAnimation(.spring()) { dragOffset = .zero }
                                viewModel.discardPlacement()
                            }
                            .padding(.leading, 16)
                            Spacer()
                        }
                        Spacer()
                    }
                }
                
                VStack {
                    HStack {
                        ConnectionStatusBadge(
                            status: multipeerManager.connectionStatus,
                            peerCount: multipeerManager.connectedPeerCount
                        )
                        .padding(.leading, 16)
                        Spacer()
                    }
                    Spacer()
                }
                .padding(.top, viewModel.isPostItReadyForPlacement || viewModel.isPolaroidReadyForPlacement ? 56 : 12)
                 
                VStack(alignment: .trailing, spacing: 12) {
                    HStack {
                        Spacer()
                        CircleButton(systemName: "arrow.counterclockwise") {
                            // 테스트용 ARWorldMap 초기화 버튼
                            viewModel.resetCurrentWorldMapForTest()
                        }
                        .padding(.trailing, 4)
                        
//                        CircleButton(systemName: "line.3.horizontal.decrease") {
//                            // TODO: 필터링 로직
//                        }
//                        .padding(.trailing, 4)
                        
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
            .task {
                viewModel.modelContext = modelContext
                viewModel.setupCurrentSpace()
            }
            .onChange(of: ObjectIdentifier(viewModel.selectedImage)) { oldValue, newValue in
                if viewModel.selectedImage.size != .zero {
                    viewModel.selectedDestination = .polaroid
                }
            }
            // 충돌용 알림
            .alert("배치 실패", isPresented: $viewModel.showOverlapAlert) {
                Button("확인", role: .cancel) { }
            } message: {
                Text("해당 위치에는 이미 다른 기록이 존재하여 붙일 수 없습니다. 다른 위치에 다시 시도해 주세요.")
            }
            
            .alert("선택된 위치에 부착하시겠습니까?", isPresented: $viewModel.showConfirmAlert) {
                Button("취소", role: .cancel) {
                    withAnimation(.spring()) { dragOffset = .zero }
                    viewModel.cancelPlacement()
                }
                
                Button("확인") {
                    withAnimation(.spring()) { dragOffset = .zero }
                    viewModel.confirmPlacement()
                }
                .foregroundStyle(.primary)
                
            } message: {
                Text("위치는 한 번 설정된 이후 수정할 수 없습니다.")
            }
        }
    }
}

struct ConnectionStatusBadge: View {
    let status: MultipeerConnectionStatus
    let peerCount: Int
    
    private var tintColor: Color {
        switch status {
        case .connected:
            return .green
        case .searching:
            return .yellow
        case .unavailable:
            return .gray
        }
    }
    
    private var title: String {
        switch status {
        case .connected:
            return peerCount > 1 ? "\(peerCount)명 연결됨" : "연결됨"
        case .searching:
            return "탐색 중"
        case .unavailable:
            return "혼자 보기"
        }
    }
    
    var body: some View {
        HStack(spacing: 8) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: "person.line.dotted.person")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.primary)
                
                Circle()
                    .fill(tintColor)
                    .frame(width: 8, height: 8)
                    .overlay {
                        Circle()
                            .stroke(.white.opacity(0.9), lineWidth: 1)
                    }
                    .offset(x: 4, y: -4)
            }
            .frame(width: 24, height: 24)
            
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)
        }
        .padding(.horizontal, 12)
        .frame(height: 36)
        .glassEffect(.regular, in: Capsule())
        .accessibilityLabel("멀티피어 연결 상태 \(title)")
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
