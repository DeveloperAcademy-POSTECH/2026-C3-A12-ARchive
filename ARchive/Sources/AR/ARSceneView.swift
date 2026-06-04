import SwiftUI
import RealityKit

struct ARSceneView: View {
    // 💡 멀티피어 공유 매니저의 상태를 실시간 관찰자로 감시
    @StateObject private var mpManager = MultipeerManager.shared
    @State var viewModel = ARSceneViewModel()
    @State private var dragOffset: CGSize = .zero
    
    var body: some View {
        NavigationStack {
            ZStack {
                ARViewContainer(isMeshVisible: viewModel.showMesh)
                    .ignoresSafeArea()
                
                VStack {
                    // 🛰️ [1] 상단: 실시간 멀티피어 주파수 모니터링 대시보드
                    HStack {
                        Image(systemName: "antenna.radiowaves.left.and.right")
                        Text(mpManager.connectedPeers.isEmpty ? "동료 탐색 레이더 가동 중..." : "아카데미 동료 결합 완료: \(mpManager.connectedPeers.count)명")
                            .bold()
                        Spacer()
                        Circle()
                            .frame(width: 9, height: 9)
                            .foregroundColor(mpManager.connectedPeers.isEmpty ? .orange : .green)
                    }
                    .font(.caption)
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Color.black.opacity(0.65))
                    .cornerRadius(10)
                    .padding(.horizontal, 20)
                    .padding(.top, 10)
                    
                    // 🕸️ [2] 우측 상단: Mesh 토글 버튼 완벽 복구!
                    HStack {
                        Spacer()
                        Button(action: { viewModel.toggleMesh() }) {
                            Text(viewModel.showMesh ? "Mesh OFF" : "Mesh ON")
                                .font(.headline)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                                .background(viewModel.showMesh ? Color.red.opacity(0.8) : Color.blue.opacity(0.8))
                                .foregroundColor(.white)
                                .cornerRadius(20)
                                .shadow(radius: 3)
                        }
                        .padding(.trailing, 20)
                        .padding(.top, 10)
                    }
                    
                    Spacer()
                    
                    // 🎁 [3] 하단: 포스트잇 투구 존 (조건문을 걷어내어 앱을 켜자마자 바로 상시 보이도록 수정)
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
                }
            }
            .navigationBarHidden(true)
            .alert("선택된 위치에 부착하시겠습니까?", isPresented: $viewModel.showConfirmAlert) {
                Button("취소", role: .cancel) {
                    withAnimation(.spring()) { dragOffset = .zero }
                    viewModel.cancelPlacement()
                }
                
                Button("확인") {
                    withAnimation(.spring()) { dragOffset = .zero }
                    viewModel.confirmPlacement()
                }
            } message: {
                Text("위치는 한 번 설정된 이후 수정할 수 없습니다.")
            }
        }
    }
}
