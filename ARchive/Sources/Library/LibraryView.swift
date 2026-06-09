//
//  LibraryView.swift
//  ARchive
//
//  Created by Jeong Eunho on 5/30/26.
//

import SwiftUI
import SwiftData
import UIKit

//MARK: -LibraryView-
struct LibraryView: View {
    @Environment(\.modelContext) private var modelContext
    
    //애니메이션
    @State private var isPhotoTab = false //false:postIt, true:photo
    @State private var toEditView = false
    @State private var scrollID: Int? = 0
    @State private var selectedIndex: Int? = 0
    var currentIndex: Int {scrollID ?? 0}
    // TODO: - 현재 선택된 Library 탭에 맞는 SwiftData 기록 목록 사용
    var currentRecords: [ARRecordModel] { isPhotoTab ? polaroidRecords : postItRecords }
    var currentContentIndex: Int { min(centerIndex ?? 0, max(currentRecords.count - 1, 0)) }
    @State private var centerIndex: Int? = 0
    
    //for GeomeryEffect
    @Namespace private var animation
    //for keyboard
    @FocusState private var isInputActive: Bool
    //원본 데이터는 ARRecordModel
    @State private var postItRecords: [ARRecordModel] = []
    // TODO: - Library 사진 탭에 표시할 SwiftData Polaroid 기록
    @State private var polaroidRecords: [ARRecordModel] = []
    
        let contentActiveWidth: CGFloat = 140   // 중앙 큰 네모 너비
        let contentActiveHeight: CGFloat = 140  // 중앙 큰 네모 높이
    
        let h_InactiveWidth: CGFloat = 8  // 주변 작은 네모 너비 (서 있는 작대기)
        let h_InactiveHeight: CGFloat = 60 // 주변 작은 네모 높이
        let v_InactiveWidth: CGFloat = 60  // 주변 작은 네모 너비 (누운 작대기)
        let v_InactiveHeight: CGFloat = 8 // 주변 작은 네모 높이
    
    
    var body: some View {
        ZStack(alignment: .top){
            Color.black
                .ignoresSafeArea(edges: .all)
            VStack(alignment: .leading){
                //MARK: 1.1 타이틀
                Text("라이브러리")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(.top,40)
                    .padding(.bottom,30)
                
                //MARK: 1.2 상단 카테고리 탭
                HStack(spacing: 16){
                    Button("포스트잇"){
                        isPhotoTab = false
                        // TODO: - PostIt 탭 전환 시 선택 index 초기화
                        centerIndex = postItRecords.isEmpty ? nil : 0
                    }.font(.title2)
                    .buttonStyle(.glassProminent)
                    .tint(isPhotoTab ? .primary : .gray)
                    .onTapGesture{
                        isPhotoTab=false
                        // TODO: - PostIt 탭 전환 시 선택 index 초기화
                        centerIndex = postItRecords.isEmpty ? nil : 0
                    }
                        
                    Button("사진"){
                        isPhotoTab = true
                        // TODO: - Polaroid 탭 전환 시 선택 index 초기화
                        centerIndex = polaroidRecords.isEmpty ? nil : 0
                    }.font(.title2)
                    .buttonStyle(.glassProminent)
                    .tint(isPhotoTab ? .gray : .primary)
                    .onTapGesture {
                        isPhotoTab=true
                        // TODO: - Polaroid 탭 전환 시 선택 index 초기화
                        centerIndex = polaroidRecords.isEmpty ? nil : 0
                    }                 }
                .padding(.bottom, 10)
                
                //MARK: 1.3 컨텐츠
                
                ZStack(alignment:.top){
                    if currentRecords.isEmpty {
                        // TODO: 빈 상태 표시
                        VStack(spacing: 12) {
                            Image(systemName: isPhotoTab ? "photo" : "note.text")
                                .font(.system(size: 44))
                                .foregroundStyle(.gray)
                            
                            Text(isPhotoTab ? "저장된 폴라로이드가 없습니다" : "저장된 포스트잇이 없습니다")
                                .font(.title3)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        GeometryReader{proxy in
                            ScrollView(isPhotoTab ? .vertical : .horizontal,showsIndicators: false)
                            {
                                let dynamicLayout = isPhotoTab
                                ? AnyLayout(VStackLayout(alignment:.trailing,spacing:16))
                                : AnyLayout(HStackLayout(alignment:.bottom,spacing:16))
                                
                                dynamicLayout{
                                    ForEach(0..<currentRecords.count,id: \.self){
                                        index in
                                        let isCenter = (centerIndex == index)
                                        let record = currentRecords[index]
                                        let postItModel = makePostItModel(from: record)
                                        let polaroidModel = makePolaroidModel(from: record)
                                        
                                        // TODO: Library 애니메이션 유지를 위해 같은 컨테이너 구조 사용
                                        ZStack(alignment: .topLeading) {
                                            RoundedRectangle(cornerRadius: isCenter ? 18 : 6)
                                                .fill(isCenter ? makeRecordBackgroundColor(postItModel: postItModel, polaroidModel: polaroidModel) : Color.gray)
                                            
                                            if isCenter, isPhotoTab {
                                                if let image = polaroidModel?.image {
                                                    // TODO: 선택된 Polaroid에는 저장된 사진 표시
                                                    Image(uiImage: image)
                                                        .resizable()
                                                        .scaledToFill()
                                                        // TODO: Polaroid 사진도 PostIt과 같은 정사각형 크기로 표시
                                                        .frame(width: contentActiveWidth, height: contentActiveHeight)
                                                        .clipShape(RoundedRectangle(cornerRadius: 18))
                                                } else {
                                                    // TODO: Polaroid 이미지 복원 실패 시 사진 영역 placeholder 표시
                                                    Image(systemName: "photo")
                                                        .font(.system(size: 36))
                                                        .foregroundStyle(.gray)
                                                        .frame(width: contentActiveWidth, height: contentActiveHeight)
                                                }
                                            } else if isCenter {
                                                // TODO: 선택된 PostIt에만 저장된 본문 표시
                                                Text(postItModel.text.isEmpty ? " " : postItModel.text)
                                                    .font(Font.SFProText.semibold.font(size: 20))
                                                    .foregroundStyle(makePostItTextColor(from: postItModel.colorName))
                                                    .minimumScaleFactor(0.5)
                                                    .lineLimit(4)
                                                    .padding(12)
                                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                                            }
                                        }
                                        //.matchedGeometryEffect(id: "postit", in: animation)
                                        .frame(
                                            width: isPhotoTab
                                            ?(isCenter ? contentActiveWidth: v_InactiveWidth)
                                            :(isCenter ? contentActiveWidth: h_InactiveWidth),
                                            height: isPhotoTab
                                            ?(isCenter ? contentActiveHeight: v_InactiveHeight)
                                            :(isCenter ? contentActiveHeight: h_InactiveHeight)
                                        )
                                    
                                        .onTapGesture {
                                            // TODO: Polaroid 수정 화면 연결
                                            if !isPhotoTab {
                                                toEditView = true
                                            }
                                        } //editview로 이동
                                        .animation(.spring(response: 0.9,dampingFraction: 0.8,blendDuration:0.5),value:isCenter)
                                        .id(index)
                                    }
                                }
                                .scrollTargetLayout()
                            }
                            .scrollTargetBehavior(.viewAligned)
                            .scrollPosition(id: $centerIndex, anchor: .center)
                            .frame(maxWidth:.infinity, alignment: isPhotoTab ? .trailing : .center)
                            .safeAreaPadding(
                                isPhotoTab ? .vertical : .horizontal,
                                isPhotoTab
                                ? (proxy.size.height / 2-(contentActiveHeight/2))
                                : (proxy.size.width / 2-(contentActiveWidth/2))
                            )
                            //햅틱
                            .sensoryFeedback(.selection,trigger: centerIndex)
                        }
                        .offset(
                            x: !isPhotoTab ? 0 : 0,
                            y: !isPhotoTab ? 330 : 0
                        )
                        .animation(.spring(response: 0.8,dampingFraction:0.8 ,blendDuration:0.5),value: isPhotoTab)
                        
                        VStack{
                            Text(makeCurrentContentTitle(from: currentRecords[currentContentIndex]))
                                .font(.largeTitle)
                                .foregroundStyle(.white)
                                .padding(10)
                            Text(currentRecords[currentContentIndex].createdAt.formatted(date: .numeric, time: .omitted))
                                .font(.headline)
                                .foregroundStyle(.white)
                        }.offset(
                            x: !isPhotoTab ? 0 : -60,
                            y: !isPhotoTab ? 150 : +200
                        ).animation(.spring(response: 0.8,dampingFraction:0.8 ,blendDuration:0.6),value: isPhotoTab)
                    }
                }
                
                //MARK: 1.5 하단 네비게이션 탭바 자리
                Spacer()
                    .frame(height: 70)
            } //vstack end
            .padding(.horizontal,16)
            
            //포스트잇 수정
            if toEditView && !isPhotoTab && !postItRecords.isEmpty {
                EditView(toEditView: $toEditView, record: postItRecords[currentContentIndex], animation: animation)
            }
        }
        .onAppear {
            // library 진입하자 마자 PostIt/Polaroid 기록 조회
            loadSavedPostIts()
        }
    }
    //spring 애니메이션. response는 속도, dampingFraction은 출렁거리는 텐션을 바꿀 수 있음.
    
    // TODO: - ARRecordModel을  Library에 연결 - postIt/polaroid
    private func loadSavedPostIts() {
        let records = DataManager.shared.fetchARRecord(context: modelContext)
        postItRecords = records.filter { record in
            guard let content = record.content else { return false }
            
            switch content {
            case .postIt:
                return true
            case .polaroid:
                // TODO: Polaroid
                return false
            }
        }
        // TODO: - SwiftData ARRecordModel 중 Polaroid 기록만 Library 사진 탭에 연결
        polaroidRecords = records.filter { record in
            guard let content = record.content else { return false }
            
            switch content {
            case .postIt:
                return false
            case .polaroid:
                return true
            }
        }
        
        centerIndex = currentRecords.isEmpty ? nil : 0
        //로그 확인용
        print("[Library] 저장된 PostIt 로드 완료 count: \(postItRecords.count)")
        print("[Library] 저장된 Polaroid 로드 완료 count: \(polaroidRecords.count)")
    }
    
    // TODO: - SwiftData ARRecordModel을 기존 PostItModel로 변환
    private func makePostItModel(from record: ARRecordModel) -> PostItModel {
        guard let content = record.content else {
            return PostItModel(
                text: "",
                authorName: record.nickName,
                dateString: record.createdAt.formatted(date: .numeric, time: .omitted),
                colorName: PostItColor.yellow.rawValue
            )
        }
        
        switch content {
        case .postIt(let text, let colorHex):
            return PostItModel(
                text: text,
                authorName: record.nickName,
                dateString: record.createdAt.formatted(date: .numeric, time: .omitted),
                colorName: colorHex
            )
        case .polaroid:
            // TODO: Polaroid
            return PostItModel(
                text: "",
                authorName: record.nickName,
                dateString: record.createdAt.formatted(date: .numeric, time: .omitted),
                colorName: PostItColor.yellow.rawValue
            )
        }
    }
    
    // TODO: - SwiftData ARRecordModel을 기존 PolaroidModel로 변환
    private func makePolaroidModel(from record: ARRecordModel) -> PolaroidModel? {
        guard let content = record.content else { return nil }
        
        switch content {
        case .postIt:
            return nil
        case .polaroid(let text, let imageData):
            return PolaroidModel(
                text: text,
                authorName: record.nickName,
                dateString: record.createdAt.formatted(date: .numeric, time: .omitted),
                image: UIImage(data: imageData)
            )
        }
    }
    
    // TODO: - 선택된 탭의 기록 본문을 Library 제목으로 표시
    private func makeCurrentContentTitle(from record: ARRecordModel) -> String {
        guard let content = record.content else { return "" }
        
        switch content {
        case .postIt(let text, _):
            return makeContentTitle(from: text)
        case .polaroid(let text, _):
            return makeContentTitle(from: text)
        }
    }
    
    // TODO: - 저장된 PostIt 본문에서 Library 제목 생성
    private func makeContentTitle(from text: String) -> String {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return "" }
        
        return String(trimmedText.prefix(10))
    }
    
    // TODO: - SwiftData에 저장된 colorName을 Library 표시용 Color로 변환
    private func makePostItColor(from colorName: String) -> Color {
        guard let postItColor = PostItColor(rawValue: colorName) else { return .yellow }
        return postItColor.color
    }
    
    // TODO: - SwiftData에 저장된 colorName을 Library 선택 PostIt 텍스트색으로 변환
    private func makePostItTextColor(from colorName: String) -> Color {
        guard let postItColor = PostItColor(rawValue: colorName) else { return PostItColor.yellow.textColor }
        return postItColor.textColor
    }
    
    // TODO: - 선택된 Library 기록의 배경색을 PostIt/Polaroid 타입에 맞게 표시
    private func makeRecordBackgroundColor(postItModel: PostItModel, polaroidModel: PolaroidModel?) -> Color {
        if isPhotoTab {
            return Color(red: 0.98, green: 0.98, blue: 0.98)
        }
        
        return makePostItColor(from: postItModel.colorName)
    }
}

#Preview {
    LibraryView()
}
