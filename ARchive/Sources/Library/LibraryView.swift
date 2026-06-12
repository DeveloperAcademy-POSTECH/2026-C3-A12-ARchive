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
    // TODO: - 현재 선택된 Library 탭에 맞는 SwiftData 기록 목록 사용
    var currentRecords: [ARRecordModel] { isPhotoTab ? polaroidRecords : postItRecords }
    var currentContentIndex: Int { min(centerIndex ?? 0, max(currentRecords.count - 1, 0)) }
    @State private var centerIndex: Int? = 0
    
    // TODO: - EditView에서 matchedGeometryEffect를 사용하지 않아 현재는 Namespace 전달 불필요
    // @Namespace private var animation
    @State private var postItRecords: [ARRecordModel] = []
    // TODO: - Library 사진 탭에 표시할 SwiftData Polaroid 기록
    @State private var polaroidRecords: [ARRecordModel] = []
    // TODO: - Preview 예시 데이터가 실제 SwiftData 조회로 덮이지 않도록 구분
    private let usesPreviewRecords: Bool
    
        let contentActiveWidth: CGFloat = 150   // 중앙 큰 네모 너비
        let contentActiveHeight: CGFloat = 150  // 중앙 큰 네모 높이
    
        let h_InactiveWidth: CGFloat = 2  // 주변 작은 네모 너비 (서 있는 작대기)
        let h_InactiveHeight: CGFloat = 60 // 주변 작은 네모 높이
        let v_InactiveWidth: CGFloat = 80  // 주변 작은 네모 너비 (누운 작대기)
        let v_InactiveHeight: CGFloat = 2 // 주변 작은 네모 높이
    
    init() {
        // TODO: - 실제 앱에서는 SwiftData에서 기록을 조회하기 위해 Preview 모드를 끔
        self.usesPreviewRecords = false
    }
    
    init(previewPostItRecords: [ARRecordModel], previewPolaroidRecords: [ARRecordModel]) {
        // TODO: - Preview에서 Library 애니메이션 확인용 예시 데이터를 바로 주입
        self.usesPreviewRecords = true
        _postItRecords = State(initialValue: previewPostItRecords)
        _polaroidRecords = State(initialValue: previewPolaroidRecords)
        _centerIndex = State(initialValue: previewPostItRecords.isEmpty ? nil : 0)
    }
    
    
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
                HStack(spacing: 48){
                    Button{
                        isPhotoTab = false
                        centerIndex = postItRecords.isEmpty ? nil : 0
                    } label: {
                        VStack(spacing: 12) {
                            Text("포스트잇")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundStyle(isPhotoTab ? .gray : .white)
                
                            Rectangle()
                                .fill(isPhotoTab ? Color.clear : Color.white)
                                .frame(width: 100, height: 3)
                        }
                    }
                    .buttonStyle(.plain)
                        
                    Button{
                        isPhotoTab = true
                        centerIndex = polaroidRecords.isEmpty ? nil : 0
                    } label: {
                        VStack(spacing: 12) {
                            Text("사진")
                                .font(.title2)
                                .fontWeight(.semibold)
                                .foregroundStyle(isPhotoTab ? .white : .gray)
                            
                            Rectangle()
                                .fill(isPhotoTab ? Color.white : Color.clear)
                                .frame(width: 100, height: 3)
                        }
                    }
                    .buttonStyle(.plain)
                }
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
                                ? AnyLayout(VStackLayout(alignment:.trailing,spacing:9))
                                : AnyLayout(HStackLayout(alignment:.bottom,spacing:9))
                                
                                dynamicLayout{
                                    ForEach(0..<currentRecords.count,id: \.self){
                                        index in
                                        let isCenter = (centerIndex == index)
                                        let record = currentRecords[index]
                                        let postItModel = makePostItModel(from: record)
                                        let polaroidModel = makePolaroidModel(from: record)
                                        let inactiveBarOpacity = makeInactiveBarOpacity(index: index)
                                        
                                        // TODO: Library 애니메이션 유지를 위해 같은 컨테이너 구조 사용
                                        ZStack(alignment: .topLeading) {
                                            if isPhotoTab {
                                                if let image = polaroidModel?.image {
                                                    Image(uiImage: image)
                                                        .resizable()
                                                        .scaledToFill()
                                                        .saturation(isCenter ? 1 : 0)
                                                        .contrast(isCenter ? 1 : 0.2)
                                                        .brightness(isCenter ? 0 : -0.12)
                                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                        .overlay {
                                                            Color.gray
                                                                .opacity(isCenter ? 0 : 0.88)
                                                        }
                                                        .opacity(isCenter ? 1 : inactiveBarOpacity)
                                                        .clipShape(RoundedRectangle(cornerRadius: isCenter ? 12 : 6))
                                                } else if isCenter {
                                                    Image(systemName: "photo")
                                                        .font(.system(size: 36))
                                                        .foregroundStyle(.gray)
                                                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                                                } else {
                                                    RoundedRectangle(cornerRadius: 6)
                                                        .fill(Color.gray)
                                                        .opacity(inactiveBarOpacity)
                                                }
                                            } else {
                                                RoundedRectangle(cornerRadius: isCenter ? 12 : 6)
                                                    .fill(isCenter ? makeRecordBackgroundColor(postItModel: postItModel) : Color.gray)
                                                    // TODO: - 선택되지 않은 PostIt 막대도 중앙에서 멀어질수록 연하게 표시
                                                    .opacity(isCenter ? 1 : inactiveBarOpacity)
                                            }
                                            
                                            // TODO: - 현재 별도 중앙 PostIt 오버레이를 사용하지 않아 빈 블록 주석처리
                                            // if !isPhotoTab, isCenter {
                                            // }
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
                                        .clipShape(RoundedRectangle(cornerRadius: isCenter ? 12 : 6))
                                    
                                        .onTapGesture {
                                            withAnimation(.spring(response: 0.55, dampingFraction: 0.86, blendDuration: 0.12)) {
                                                toEditView = true //editview
                                            }
                                        }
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
                            .sensoryFeedback(.impact(weight: .heavy, intensity: 1.0),trigger: centerIndex)
                        }
                        .offset(
                            x: !isPhotoTab ? 0 : 45,
                            y: !isPhotoTab ? 330 : 0
                        )
                        .animation(.spring(response: 0.8,dampingFraction:0.9 ,blendDuration:0.8),value: isPhotoTab)
                        
                        VStack(alignment: isPhotoTab ? .trailing : .center){
                            Text(makeCurrentContentTitle(from: currentRecords[currentContentIndex]))
                                .font(.title)
                                .foregroundStyle(.white)
                                .multilineTextAlignment(isPhotoTab ? .trailing : .center)
                                // TODO: - PostIt 최대 3줄까지 표시
                                .lineLimit(isPhotoTab ? 1 : 3)
                                .padding(.bottom,10)
                            Text(currentRecords[currentContentIndex].createdAt.formatted(date: .numeric, time: .omitted))
                                .font(.headline)
                                .foregroundStyle(.gray)
                                // TODO: - Polaroid 프리뷰에서는 날짜 텍스트를 오른쪽 정렬로 표시
                                .multilineTextAlignment(isPhotoTab ? .trailing : .center)
                        }
                        .frame(maxWidth: .infinity, alignment: isPhotoTab ? .trailing : .center)
                        .offset(
                            // TODO: - 사진 탭 제목/날짜를 선택된 Polaroid 왼쪽 중단에 배치
                            x: !isPhotoTab ? 0 : -120,
                            y: !isPhotoTab ? 150 : 225
                        )
                        .animation(.spring(response: 0.8,dampingFraction:0.8 ,blendDuration:0.6),value: isPhotoTab)
                    }
                }
                Spacer()
                    .frame(height: 70)
            } //vstack end
            .padding(.horizontal,16)
            
            //포스트잇,폴라로이드 수정
            if toEditView && !currentRecords.isEmpty {
                EditView(toEditView: $toEditView, record: currentRecords[currentContentIndex]) {
                    // TODO: - EditView에서 ARRecordModel 삭제 후 Library SwiftData 목록 다시 조회
                    loadSavedPostIts()
                }
                    .transition(.asymmetric(
                        insertion: .scale(scale: 0.94).combined(with: .opacity),
                        removal: .scale(scale: 0.98).combined(with: .opacity)
                    ))
                    .zIndex(2)
            }
        }
        .onAppear {
            guard !usesPreviewRecords else { return }
            loadSavedPostIts()
        }
    }
    //spring 애니메이션. response는 속도, dampingFraction은 출렁거리는 텐션을 바꿀 수 있음.
    
    // TODO: - ARRecordModel을  Library에 연결 - postIt
    private func loadSavedPostIts() {
        let records = DataManager.shared.fetchARRecord(context: modelContext)
        postItRecords = records.filter { record in
            guard let content = record.content else { return false }
            
            switch content {
            case .postIt:
                return true
            case .polaroid:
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
       /* //로그용
        print("[Library] 전체 PostIt 로드 완료 count: \(postItRecords.count)")
        print("[Library] 전체 Polaroid 로드 완료 count: \(polaroidRecords.count)")*/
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
            // TODO: - PostIt은 내용이 길어도 Library에서 전체 내용을 줄바꿈으로 표시
            return makePostItContentTitle(from: text)
        case .polaroid(let text, _):
            return makeContentTitle(from: text)
        }
    }
    
    // TODO: - 저장된 PostIt 본문 전체를 Library 제목으로 표시
    private func makePostItContentTitle(from text: String) -> String {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return "" }
        
        return trimmedText
    }
    
    // TODO: - 저장된 PostIt/Polaroid 본문에서 Library 제목 생성
    private func makeContentTitle(from text: String) -> String {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return "" }
        
        // TODO: - Library에 표시되는 글자는 10자로 제한하고 초과 시 줄임 표시 추가
        if trimmedText.count > 10 {
            return "\(String(trimmedText.prefix(10))).."
        }
        
        return trimmedText
    }
    
    // TODO: - SwiftData에 저장된 colorName을 Library 표시용 Color로 변환
    private func makePostItColor(from colorName: String) -> Color {
        guard let postItColor = PostItColor(rawValue: colorName) else { return .yellow }
        return postItColor.color
    }
    
    
    // TODO: - 선택된 Library 기록의 배경색을 PostIt/Polaroid 타입에 맞게 표시
    private func makeRecordBackgroundColor(postItModel: PostItModel) -> Color {
        if isPhotoTab {
            // TODO: - Polaroid 스크롤 시 사진 뒤의 흰 배경이 함께 움직이지 않도록 투명 처리
            return .clear
        }
        return makePostItColor(from: postItModel.colorName)
    }
    
    // TODO: - Library 막대 원근감을 위해 선택 index와의 거리에 따른 투명도
    private func makeInactiveBarOpacity(index: Int) -> Double {
        guard let centerIndex else { return 0.35 }
        
        let distance = abs(index - centerIndex)
        switch distance {
        case 0:
            return 1
        case 1:
            return 0.68
        case 2:
            return 0.55
        case 3:
            return 0.28
        default:
            return 0.14
        }
    }
}

#Preview {
    // TODO: - Library 애니메이션 확인용 PostIt/Polaroid 예시 데이터
    let postItRecords = (0..<30).map { index in
        ARRecordModel(
            nickName: "euno",
            content: .postIt(
                text: "프리뷰 포스트잇 \(index + 1)",
                colorHex: PostItColor.allCases[index % PostItColor.allCases.count].rawValue
            ),
            anchorID: UUID(),
            authorID: "preview-user",
            spaceID: UUID()
        )
    }
    
    // TODO: - Library 사진 탭 애니메이션 확인용 Polaroid 예시 데이터
    let polaroidRecords = (0..<30).map { index in
        ARRecordModel(
            nickName: "euno",
            content: .polaroid(
                text: "프리뷰 폴라로이드 \(index + 1)",
                imageData: makeLibraryPreviewImage(index: index)
            ),
            anchorID: UUID(),
            authorID: "preview-user",
            spaceID: UUID()
        )
    }
    
    LibraryView(previewPostItRecords: postItRecords, previewPolaroidRecords: polaroidRecords)
}

// TODO: - Preview Polaroid 예시 이미지 생성을 위한 임시 이미지 데이터
private func makeLibraryPreviewImage(index: Int) -> Data {
    let colors: [UIColor] = [
        .systemPink,
        .systemOrange,
        .systemYellow,
        .systemGreen,
        .systemMint,
        .systemCyan,
        .systemBlue,
        .systemPurple,
        .systemIndigo,
        .systemBrown
    ]
    let renderer = UIGraphicsImageRenderer(size: CGSize(width: 240, height: 240))
    let image = renderer.image { context in
        colors[index % colors.count].setFill()
        context.fill(CGRect(x: 0, y: 0, width: 240, height: 240))
        
        UIColor.white.withAlphaComponent(0.35).setFill()
        context.cgContext.fillEllipse(in: CGRect(x: 48, y: 44, width: 144, height: 144))
    }
    
    return image.pngData() ?? Data()
}
