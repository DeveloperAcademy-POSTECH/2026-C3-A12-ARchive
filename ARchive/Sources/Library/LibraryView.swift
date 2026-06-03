//
//  LibraryView.swift
//  ARchive
//
//  Created by Jeong Eunho on 5/30/26.
//

import SwiftUI

enum LibraryType{
    case postIt
    case photo
}

//MARK: 1. LibraryView
struct LibraryView: View {
    @State private var searchKeyword = ""
    //애니메이션
    @State private var isPhotoTab = false //true:photo, false:postIt
    @State private var isBigPostIt = false
    @State private var isBigPhoto = false
    
    @State private var postItText = ""
    //for marchedGeomeryEffect
    @Namespace private var animation
    //for keyboard
    @FocusState private var isInputActive: Bool
    
    @State private var scrollID: Int? = 0
    @State private var selectedIndex: Int? = 0
    
    var currentIndex: Int {scrollID ?? 0}
    @State private var centerIndex: Int? = 0
    
    //테스트용 예시
    
    @State private var postIts: [PostItData] = {
        let colors: [Color] = [.yellow, .green, .pink, .orange, .cyan]
        return (0..<30).map { i in
            PostItData(
                title: "내용요약 \(i+1)",
                date: "26.05.\(30+i)",
                content: "\(i+1)번째 포스트잇 내용\n터치해서 수정해보세요!",
                color: colors[i % colors.count]
            )
        }
    }()
    
    // 가로 모드일 때
        let h_ActiveWidth: CGFloat = 140   // 중앙 큰 네모 너비
        let h_ActiveHeight: CGFloat = 140  // 중앙 큰 네모 높이
        let h_InactiveWidth: CGFloat = 8  // 주변 작은 네모 너비 (서 있는 작대기)
        let h_InactiveHeight: CGFloat = 60 // 주변 작은 네모 높이
        
        // 세로 모드일 때 (오른쪽 벽에 붙음)
        let v_ActiveWidth: CGFloat = 140  // 중앙 큰 네모 너비 (누운 포스트잇)
        let v_ActiveHeight: CGFloat = 140  // 중앙 큰 네모 높이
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
                    }.font(.title2)
                    .buttonStyle(.glassProminent)
                    .tint(isPhotoTab ? .primary : .gray)
                    .onTapGesture{
                        switchTab(toPhoto: false)
                    }
                        
                    Button("사진"){
                        isPhotoTab = true
                    }.font(.title2)
                    .buttonStyle(.glassProminent)
                    .tint(isPhotoTab ? .gray : .primary)
                    .onTapGesture {
                        switchTab(toPhoto: true)
                    } //이부분 간소화할 수 있는지 검토 (Tapgesture)
                }
                .padding(.bottom, 10)
                /*
                HStack(spacing:30){
                    VStack(spacing: 8){
                        Text("포스트잇")
                            .font(.title3.bold())
                            .foregroundStyle(!isPhotoTab ? .white : .gray)
                        Rectangle()
                            .fill(!isPhotoTab ? Color.white : Color.clear)
                            .frame(width: 100, height: 2)
                    }.onTapGesture {switchTab(toPhoto: false)}
                    VStack(spacing: 8){
                        Text("사진")
                            .font(.title3.bold())
                            .foregroundStyle(!isPhotoTab ? .white : .gray)
                        Rectangle()
                            .fill(!isPhotoTab ? Color.clear : Color.white)
                            .frame(width: 60, height: 2)
                    }.onTapGesture {switchTab(toPhoto: true)}
                }
                .padding(.bottom, 20)
                .padding(.trailing,200)
                 */
                
                //MARK: 1.3 서치바
                SearchBar(searchText: $searchKeyword)
                    .padding(.bottom,10)
                
                //MARK: 1.4 컨텐츠
                
                ZStack(alignment:.top){
                    GeometryReader{proxy in
                        ScrollView(isPhotoTab ? .vertical : .horizontal,showsIndicators: false)
                        {
                            let dynamicLayout = isPhotoTab
                            ? AnyLayout(VStackLayout(alignment:.trailing,spacing:16))
                            : AnyLayout(HStackLayout(alignment:.bottom,spacing:16))
                            
                            dynamicLayout{
                                ForEach(0..<postIts.count,id: \.self){
                                    index in
                                    let isCenter = (centerIndex == index)
                                    RoundedRectangle(cornerRadius: isCenter ? 16 : 6)
                                        .fill(isCenter ? postIts[index].color : Color.gray)
                                        .frame(
                                            width: isPhotoTab
                                            ?(isCenter ? v_ActiveWidth: v_InactiveWidth)
                                            :(isCenter ? h_ActiveWidth: h_InactiveWidth),
                                            height: isPhotoTab
                                            ?(isCenter ? v_ActiveHeight: v_InactiveHeight)
                                            :(isCenter ? h_ActiveHeight: h_InactiveHeight)
                                        )
                                        
                                        .animation(.spring(response: 0.5,dampingFraction: 0.8,blendDuration:0),value:isCenter)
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
                            ? (proxy.size.height / 2-(v_ActiveHeight/2))
                            : (proxy.size.width / 2-(h_ActiveWidth/2))
                        )
                        .sensoryFeedback(.selection,trigger: centerIndex)
                    }.offset(
                        x: !isPhotoTab ? 0 : 0,
                        y: !isPhotoTab ? 300 : 0
                    )
                    .animation(.spring(response: 0.8,dampingFraction:0.8 ,blendDuration:0.5),value: isPhotoTab)
                    VStack{
                        Text(postIts[centerIndex ?? 0].title)
                            .font(.largeTitle)
                            .foregroundStyle(.white)
                            .padding(10)
                        Text(postIts[centerIndex ?? 0].date)
                            .font(.headline)
                            .foregroundStyle(.white)
                    }.offset(
                        x: !isPhotoTab ? 0 : -60,
                        y: !isPhotoTab ? 150 : +150
                    ).animation(.spring(response: 0.8,dampingFraction:0.8 ,blendDuration:0.6),value: isPhotoTab)
                }
                /*
                GeometryReader{ geo in
                    VStack(spacing: 10){
                        //내용
                        VStack(spacing: 10){
                            Text(postIts[currentIndex].content)
                                .font(.title3.bold())
                                .foregroundStyle(.white)
                            Text(postIts[currentIndex].date)
                                .font(.title3)
                                .foregroundStyle(.gray)
                        }
                        .offset(
                            x: !isPhotoTab ? 0 : -60,
                            y: !isPhotoTab ? 0 : +100
                        )
                        Spacer()
                        if !isPhotoTab{
                            Image(systemName: "chevron.up.2")
                                .font(.title2)
                                .foregroundStyle(.white)
                        }
                        //다이얼이랑 포스트잇 묶음
                        ZStack(alignment: .bottom){
                            //다이얼 눈금
                            ScrollView(.horizontal, showsIndicators: false){
                                HStack(spacing: 12) {
                                    ForEach(0..<postIts.count, id: \.self) { i in
                                        Rectangle()
                                            .fill(Color.gray.opacity(0.6))
                                            .frame(width: 2, height: 50)
                                        //스크롤뷰에게 눈금의 인덱스 전달
                                            .id(i)
                                    }
                                }
                                .scrollTargetLayout()
                            }
                            .safeAreaPadding(.horizontal,(geo.size.width/2)-1)
                            .scrollTargetBehavior(.viewAligned)
                            .scrollPosition(id:$scrollID)
                            .sensoryFeedback(.selection,trigger:scrollID)
                            //포스트잇 카테고리
                            ZStack{
                                if !isPhotoTab{
                                    if !isBigPostIt{
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(postIts[currentIndex].color)
                                            .matchedGeometryEffect(id: "postIt", in: animation)
                                            .onTapGesture {
                                                withAnimation(.spring(response:0.6, dampingFraction: 0.9, blendDuration: 0.75)){
                                                    isBigPostIt=true
                                                }
                                            }
                                    }else{
                                        Color.clear
                                    }
                                }else{ //사진 카테고리
                                    if !isBigPhoto{
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(.clear)
                                            .matchedGeometryEffect(id: "photo", in: animation)
                                            .overlay(
                                                Image("sampleImage")
                                                    .resizable()
                                                //.scaledToFit()
                                                    .frame(width:130,height:130)
                                                    .padding(30)
                                            )
                                            .onTapGesture {
                                                withAnimation(.spring(response:0.6, dampingFraction: 0.9,blendDuration: 0.6)){
                                                    isBigPhoto = true
                                                }
                                            }
                                    }else {
                                        Color.clear
                                    }
                                }
                            }
                            .frame(width:130,height:130)
                            .onTapGesture{
                                
                            }
                            .rotationEffect(.degrees(isPhotoTab ? 90 : 0))
                        } //다이얼&포스트잇 묶음
                        .safeAreaPadding(.horizontal,(geo.size.width/2)-1)
                        .scrollTargetBehavior(.viewAligned)
                        .scrollPosition(id:$scrollID)
                        .frame(width: geo.size.width)
                        .rotationEffect(.degrees(isPhotoTab ? -90 : 0))
                        .offset(
                            x: isPhotoTab ? (geo.size.width/2)-50 : 0,
                            y: isPhotoTab ? (geo.size.height/2)-330 : (geo.size.height/2)-200
                        )
                    }
                    .frame(maxWidth: .infinity,alignment: .center)
                    .padding(.bottom,60)
                }*/
                //MARK: 1.5하단 네비게이션 탭바 자리
                RoundedRectangle(cornerRadius: 30)
                    .frame(width:170,height:70)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity,alignment: .center)
            } //vstack end
            .padding(.horizontal,16)
            //포스트잇 수정
            if isBigPostIt{
                EditPostItView(
                    isBigPostIt: $isBigPostIt, text: Binding(get:{postIts[currentIndex].content},set:{postIts[currentIndex].content = $0}),postColor: postIts[currentIndex].color, animation: animation
                ).transition(.identity)
            }
            //사진 수정
            if isBigPhoto{
                EditPhotoView(
                    
                )
            }
        }
    }
    //애니메이션 함수
    //spring 애니메이션. response는 속도, dampingFraction은 출렁거리는 텐션을 바꿀 수 있음.
    private func switchTab(toPhoto: Bool){
        withAnimation(.spring(response: 0.75,dampingFraction:0.9,blendDuration:0.9)){
            isPhotoTab = toPhoto
        }
    }
}



#Preview {
    LibraryView()
}
