//
//  LibraryView.swift
//  ARchive
//
//  Created by Jeong Eunho on 5/30/26.
//

import SwiftUI

//MARK: -LibraryView-
struct LibraryView: View {
    //애니메이션
    @State private var isPhotoTab = false //false:postIt, true:photo
    @State private var isEditView = false
    @State private var scrollID: Int? = 0
    @State private var selectedIndex: Int? = 0
    var currentIndex: Int {scrollID ?? 0}
    @State private var centerIndex: Int? = 0
    
    //for GeomeryEffect
    @Namespace private var animation
    //for keyboard
    @FocusState private var isInputActive: Bool
    
    
    
    
    //테스트용 예시 데이터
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
    
        let h_ActiveWidth: CGFloat = 140   // 중앙 큰 네모 너비
        let h_ActiveHeight: CGFloat = 140  // 중앙 큰 네모 높이
        let h_InactiveWidth: CGFloat = 8  // 주변 작은 네모 너비 (서 있는 작대기)
        let h_InactiveHeight: CGFloat = 60 // 주변 작은 네모 높이
        
        let v_ActiveWidth: CGFloat = 140  // 중앙 큰 네모 너비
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
                        isPhotoTab=false
                    }
                        
                    Button("사진"){
                        isPhotoTab = true
                    }.font(.title2)
                    .buttonStyle(.glassProminent)
                    .tint(isPhotoTab ? .gray : .primary)
                    .onTapGesture {
                        isPhotoTab=true
                    }                 }
                .padding(.bottom, 10)
                
                //MARK: 1.3 컨텐츠
                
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
                                        
                                        .onTapGesture {
                                            isEditView = true
                                        } //editview랑 연결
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
                            ? (proxy.size.height / 2-(v_ActiveHeight/2))
                            : (proxy.size.width / 2-(h_ActiveWidth/2))
                        )
                        //햅틱
                        .sensoryFeedback(.selection,trigger: centerIndex)
                    }.offset(
                        x: !isPhotoTab ? 0 : 0,
                        y: !isPhotoTab ? 330 : 0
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
                        y: !isPhotoTab ? 150 : +200
                    ).animation(.spring(response: 0.8,dampingFraction:0.8 ,blendDuration:0.6),value: isPhotoTab)
                }
                
                //MARK: 1.5 하단 네비게이션 탭바 자리
                RoundedRectangle(cornerRadius: 30)
                    .frame(width:170,height:70)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity,alignment: .center)
            } //vstack end
            .padding(.horizontal,16)
            //포스트잇 수정
            if isEditView{
                EditView(
                    isEditView: $isEditView, text: Binding(get:{postIts[centerIndex ?? 0].content},set:{postIts[centerIndex ?? 0].content = $0}),postColor: postIts[centerIndex ?? 0].color, animation: animation
                ).transition(.identity)
            }
        }
    }
    //spring 애니메이션. response는 속도, dampingFraction은 출렁거리는 텐션을 바꿀 수 있음.
}

#Preview {
    LibraryView()
}
