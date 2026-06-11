//
//  PolaroidCreationView.swift
//  ARchive
//
//  Created by JENNA on 5/29/26.
//

import SwiftUI

struct PolaroidCreateView: View {
    @StateObject private var viewModel = PolaroidCreateViewModel()
    var initialImage: UIImage
    @Binding var isReadyForPlacement: Bool
    @Binding var createdPolaroidModel: PolaroidModel?
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            VStack {
                Spacer()
                
                ZStack (alignment: .top) {
                    PolaroidComponent(
                        polaroidModel: PolaroidModel(
                            text: "",
                            authorName: viewModel.currentPolaroidModel.authorName,
                            dateString: viewModel.currentPolaroidModel.dateString,
                            image: viewModel.currentPolaroidModel.image
                        )
                    )
                    .frame(width: 300, height: 420, alignment: .center)
                    
                    VStack {
//                        Rectangle()
//                            .foregroundStyle(.clear)
//                            .frame(width: 260, height: 260)
//                            .contentShape(Rectangle())
//                            .onTapGesture {
//                                viewModel.showInternalAlert = true
//                            }
//                            .padding(.top, 45)
                        ZStack {
                            // 1. 사진이 아직 없을 때 (가이드 상태)
                            if viewModel.polaroidImage == UIImage() {
                                RoundedRectangle(cornerRadius: 12)
                                    .foregroundStyle(Color(red: 0.92, green: 0.91, blue: 0.91))
                                
                                // 점선 테두리 얹기
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        Color(red: 0.6, green: 0.6, blue: 0.6), // 테두리 색상
                                        style: StrokeStyle(
                                            lineWidth: 2,       // 선의 두께
                                            dash: [8, 4]        // [점선의 길이, 공백의 길이]
                                        )
                                    )
                                
                                VStack {
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 48))
                                        .foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6))
                                    Text("사진 추가하기")
                                        .font(Font.custom("SFProText-semibold", size: 18))
                                        .foregroundStyle(Color(red: 0.6, green: 0.6, blue: 0.6))
                                }
                            } else {
                                // 2. 사진이 선택되었을 때
                                RoundedRectangle(cornerRadius: 12)
                                    .foregroundStyle(.clear)
                            }
                        }
                        .frame(width: 260, height: 260)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.showInternalAlert = true
                        }
                        .padding(.top, 50)
                        
                        Spacer()
                        
                        // 한 줄 텍스트 입력
                        TextField("내용을 입력하세요", text: $viewModel.inputText)
                            .font(Font.custom("SFProText-semibold", size: 20))
                            .foregroundColor(.black)
                            .frame(width: 250, alignment: .leading)
                            .onChange(of: viewModel.inputText) { oldValue, newValue in
                                // 15자 제한 로직
                                if newValue.count > viewModel.maxCharacterLimit {
                                    viewModel.inputText = String(newValue.prefix(viewModel.maxCharacterLimit))
                                }
                            }
                        
                        Spacer()
                        
                        // 글자 수 실시간 표시
                        Text("\(viewModel.inputText.count)/\(viewModel.maxCharacterLimit)")
                            .font(Font.custom("SFProText-regular", size: 11))
                            .foregroundStyle(Color(red: 0.5, green: 0.5, blue: 0.5).opacity(0.4))
                            .frame(width: 250, alignment: .trailing) // 오른쪽 아래 정렬
                            .padding(.bottom, 20)
                    }
                    .frame(width: 300, height: 420)
                }
                
                Spacer()
            }
            // 상단 툴바
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        /*// TODO: Polaroid는 실제 AR 배치 후 anchorID가 생긴 시점에 SwiftData로 저장
                        viewModel.savePolaroidToCloudKit(
                            anchorID: UUID(),
                            authorID: "User_Jenna",
                            spaceID: UUID()
                        )*/
                        print("폴라로이드 저장하기")
                        createdPolaroidModel = viewModel.currentPolaroidModel
                        isReadyForPlacement = true
                        dismiss()
                    } label: {
                        Image(systemName: "checkmark")
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.circle) // 이걸 해야지 원형으로 배경색 들어가짐
                    .tint(.blue)
                    .disabled(viewModel.isButtonDisabled)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.blackBg.ignoresSafeArea())
            .onAppear {
                if viewModel.polaroidImage == UIImage() {
                    viewModel.polaroidImage = initialImage
                }
            }
            .background(
                PhotoSelectionTrigger(isPresented: $viewModel.showInternalAlert, selectedImage: $viewModel.polaroidImage)
            )
        }
    }
}

//#Preview {
//    PolaroidCreateView()
//}
