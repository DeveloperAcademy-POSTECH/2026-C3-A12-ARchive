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
    
    
    var body: some View {
        ZStack(alignment: .top){
            Color.black
                .ignoresSafeArea(edges: .all)
            VStack(alignment: .leading, spacing:0){
                //MARK: 1.1 타이틀
                Text("라이브러리")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(.top,30)
                    .padding(.bottom,30)
                //MARK: 1.2 상단 카테고리 탭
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
                //MARK: 1.3 서치바
                SearchBar(searchText: $searchKeyword)
                    .padding(.bottom,100)
                Spacer()
                //MARK: 1.4 컨텐츠
                GeometryReader{ geo in
                    VStack(spacing: 10){
                        //내용
                        VStack(spacing: 10){
                            Text("내용요약이요")
                                .font(.largeTitle.bold())
                                .foregroundStyle(.white)
                            Text("2026.05.30")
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
                        //눈금
                        ZStack(alignment: .bottom){
                            HStack(spacing: 10) {
                                ForEach(0..<40) { i in
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.6))
                                        .frame(width: 2, height: 60)
                                }
                            }.frame(width:geo.size.width)
                            //포스트잇 카테고리
                            ZStack{
                                if !isPhotoTab{
                                    if !isBigPostIt{
                                        RoundedRectangle(cornerRadius: 20)
                                            .fill(.yellow)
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
                                            .fill(.yellow)
                                            .matchedGeometryEffect(id: "photo", in: animation)
                                            .overlay(
                                                Image(systemName: "cat.fill")
                                                    .resizable()
                                                    .scaledToFit()
                                                    .foregroundColor(.white)
                                                    .padding(30)
                                            )
                                            .onTapGesture {
                                                withAnimation(.spring(response:0.6, dampingFraction: 0.75,blendDuration: 0.75)){
                                                    isBigPhoto = true
                                                }
                                            }
                                    }else {
                                        Color.clear
                                    }
                                }
                            }
                            .frame(width:130,height:130)
                            .rotationEffect(.degrees(isPhotoTab ? 90 : 0))
                        }
                        .frame(width: geo.size.width)
                        .rotationEffect(.degrees(isPhotoTab ? -90 : 0))
                        .offset(
                            x: isPhotoTab ? (geo.size.width/2)-40 : 0,
                            y: isPhotoTab ? (geo.size.height/2)-300 : (geo.size.height/2)-200
                        )
                    }
                    .frame(maxWidth: .infinity,alignment: .center)
                    .padding(.bottom,60)
                }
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
                    isBigPostIt: $isBigPostIt, text: $postItText, animation: animation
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
    private func switchTab(toPhoto: Bool){
        withAnimation(.spring(response: 0.75,dampingFraction:0.9,blendDuration:0.9)){
            isPhotoTab = toPhoto
        }
    }
}

struct EditPostItView: View {
    @State private var isEditing = false
    @FocusState private var isInputActive: Bool
    @Binding var isBigPostIt: Bool
    @Binding var text: String
    
    // 부모뷰의 네임스페이스를 전달받는 변수
    var animation: Namespace.ID
    
    var body: some View {
        ZStack(alignment: .top) {
            //배경 레이어
            Color.black
                .ignoresSafeArea()
                //ontapgesture 제거
            
            //포스트잇 본문 레이어
            VStack(spacing: 0) {
                Spacer()
                
                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color.yellow)
                        .matchedGeometryEffect(id: "postIt", in: animation)
                        .shadow(radius: 20)
                        .onTapGesture {
                            isEditing = true
                            isInputActive = true
                        }
                    
                    if isEditing {
                        TextEditor(text: $text)
                            .font(.title2.bold())
                            .foregroundColor(.black)
                            .padding(20)
                            .scrollContentBackground(.hidden)
                            .focused($isInputActive)
                    } else {
                        Text(text)
                            .font(.title2.bold())
                            .foregroundColor(.black)
                            .padding(28)
                    }
                }
                .frame(width: 320, height: 350)
                .offset(y: isInputActive ? -50 : 0)
                .animation(.spring(), value: isInputActive)
                
                Spacer()
                Spacer()
            }
            HStack {
                // 뒤로가기 버튼
                Button(action: { closeView() }) {
                    Image(systemName: "chevron.left")
                        .font(.body.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .buttonBorderShape(.circle)
                .tint(.gray)
                
                Spacer()
                
                // 타이틀
                VStack {
                    Text("기록수정")
                        .font(.headline)
                        .foregroundStyle(.white)
                }
                
                Spacer()
                
                // 우측 버튼들
                if isEditing {
                    Button("완료") {
                        isEditing = false
                        isInputActive = false
                    }
                    .font(.headline)
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .buttonBorderShape(.capsule)
                } else {
                    Menu {
                        Button {
                            isEditing = true
                            isInputActive = true
                        } label: {
                            Label("수정하기", systemImage: "pencil")
                        }
                        Button(role: .destructive) {
                            // 삭제 로직
                            closeView()
                        } label: {
                            Label("삭제하기", systemImage: "trash")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.body.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.circle)
                    .tint(.gray)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .zIndex(1)
            
        }
    }
    
    private func closeView() {
        isEditing = false //편집모드 해제
        isInputActive = false //키보드 해제
        withAnimation(.spring(response: 0.8, dampingFraction: 0.5, blendDuration: 0)) {
            isBigPostIt = false //큰 포스트잇 화면 해제
        }
    }
}
//시계 다이얼 말고 캐러샐로 해보자잉.

struct EditPhotoView: View {
    var body: some View {
        
    }
}

//MARK: 2. 커스텀 부분
//for library content type
struct TypeButton:View{
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View{
        Button(action: action){
            VStack(){
                Text(title)
                    .font(.headline)
                    .foregroundStyle(isSelected ? .white: .secondary)
                Rectangle()
                    .fill(isSelected ? .white : .secondary)
                    .frame(height: 2)
            }
        }
        .buttonStyle(.plain)
        .frame(minWidth:70, minHeight:44)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

//custom SearchBar
struct SearchBar: View{
    @Binding var searchText: String
    var body: some View{
        HStack(spacing:10){
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.gray)
                .accessibilityHidden(true)
            TextField("search anything", text:$searchText)
                .submitLabel(.search)
                .disableAutocorrection(true)
                
            if !searchText.isEmpty{
                Button{
                    searchText = ""
                }label:{
                    Image (systemName: "xmark.circle.fill")
                        .foregroundStyle(.gray)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("검색어 지우기")
            }
        }
        .padding(.horizontal,12)
        .frame(height:44)
        .background{
            RoundedRectangle(cornerRadius: 30, style: .continuous)
                .fill(.gray.opacity(0.5))
        }
    }
}


#Preview {
    LibraryView()
}
