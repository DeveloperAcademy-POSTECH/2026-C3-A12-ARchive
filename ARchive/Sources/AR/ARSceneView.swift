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
    @State private var currentSpace: ARSpaceModel?
    @State private var restoredPostItRecords: [ARRecordModel] = []
    @State private var isARSpaceReady: Bool = false
    //test 용
    private let currentNickname = "euno"
    private let currentAuthorID = "user-123"
    private let currentSpaceID = UUID()
    
    var body: some View {
        NavigationStack {
            ZStack {
                if isARSpaceReady {
                    ARViewContainer(
                        isMeshVisible: viewModel.showMesh,
                        worldMapData: currentSpace?.worldData,
                        postItRecords: restoredPostItRecords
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
                
                VStack(alignment: .trailing, spacing: 12) {
                    HStack {
                        Spacer()
                        CircleButton(systemName: "arrow.counterclockwise") {
                            // 테스트용 ARWorldMap 초기화 버튼
                            resetCurrentWorldMapForTest()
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
            .onAppear {
                setupCurrentSpace()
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
    
    // TODO: - SwiftData 저장을 위한 modelContext 및 기본 ARSpaceModel 주입
    private func setupCurrentSpace() {
        let space: ARSpaceModel
        
        if let savedSpace = DataManager.shared.fetchDefaultARSpace(context: modelContext) {
            space = savedSpace
        } else {
            // 앱 재실행 복원을 위해 매번 UUID를 새로 쓰지 않고 기본 ARSpaceModel을 저장해서 재사용
            let newSpace = ARSpaceModel(spaceName: "기본 공간")
            DataManager.shared.saveARSpace(newSpace, context: modelContext)
            space = newSpace
        }
        
        currentSpace = space
        restoredPostItRecords = DataManager.shared.fetchARRecords(spaceID: space.id, context: modelContext)
        // AR 공간 준비 및 복원 대상 기록 확인용 로그
        print("[ARScene] 공간 준비 완료 spaceID: \(space.id), restoredPostItCount: \(restoredPostItRecords.count)")
        
        viewModel.nickName = currentNickname
        viewModel.authorID = currentAuthorID
        viewModel.spaceID = space.id
        viewModel.modelContext = modelContext
        viewModel.currentSpace = space
        // 기본 공간과 저장 기록이 준비된 뒤 ARViewContainer를 생성해서 앱 진입 시 세션 2회 실행 방지
        isARSpaceReady = true
    }
    
    // TODO: - 테스트용 ARWorldMap 초기화 버튼 액션
    private func resetCurrentWorldMapForTest() {
        guard let currentSpace else {
            print("[ARWorldMap] 초기화 실패: currentSpace 없음")
            return
        }
        
        // 저장된 ARWorldMap을 비워 다른 장소에서도 새롭게 스캔할 수 있게 준비
        DataManager.shared.clearWorldMap(for: currentSpace, context: modelContext)
        currentSpace.worldData = nil
        
        // 기존 저장 기록 fallback 복원이 새 테스트 공간에 뜨지 않도록 화면 복원 목록만 비움
        restoredPostItRecords = []
        
        // 현재 AR 화면과 tracking을 초기화해서 새 장소 테스트 시작
        ARManager.shared.resetSessionForNewSpaceTest()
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
