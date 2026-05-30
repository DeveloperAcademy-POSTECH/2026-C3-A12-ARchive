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
    @State private var selectedType: LibraryType = .postIt
    @State private var searchKeyword = ""
    let sampleData = ARtext.sample
    var body: some View {
        ZStack{
            Color.black
                .ignoresSafeArea(edges: .all)
            VStack(alignment: .leading, spacing:0){
                //Title (라이브러리)
                Text("라이브러리")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .padding(.bottom,30)
                //상단 카테고리 탭
                HStack{
                    TypeButton(
                        title: "포스트잇",
                        isSelected: selectedType == .postIt
                    ){selectedType = .postIt}
                    
                    TypeButton(
                        title: "사진",
                        isSelected: selectedType == .photo
                    ){selectedType = .photo}
                }
                .padding(.bottom, 20)
                .padding(.trailing,200)
                //서치바
                SearchBar(searchText: $searchKeyword)
                Spacer()
                //컨텐츠
                ARtextView(sampleContent: sampleData)
                    .frame(maxWidth: .infinity,alignment: .center)
                    
                //하단 네비게이션 탭바
                
            }
            .padding(.leading, 16)
            .padding(.trailing, 16)
            .padding(.top,30)
            .padding(.bottom,80)
        }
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

struct ARtextView: View{
    let sampleContent: ARtext
    var body: some View{
        VStack(spacing:130){
            PreviewContentView(sampleContent: sampleContent)
            PreviewPostItView(sampleContent: sampleContent)
        }
    }
}
struct PreviewContentView: View{
    let sampleContent: ARtext
    var body: some View{
        VStack{
            Text(sampleContent.content)
                .font(.title2)
                .foregroundStyle(.white)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 10)
                .padding(.vertical, 10)
            HStack{
                Text(sampleContent.date, format: .dateTime.year().month().day())
                    .font(.headline)
                    .foregroundStyle(Color(.secondaryLabel))
                Text(sampleContent.author)
                    .font(.caption)
                    .foregroundStyle(Color(.secondaryLabel))
            }
        }
    }
}

struct PreviewPostItView: View{
    let sampleContent: ARtext
    var body: some View{
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(sampleContent.postItColor)
            .frame(width:120, height: 120)
            .accessibilityLabel(sampleContent.content)
    }
}
//MARK: 3. 프리뷰용 샘플 데이터

struct ARtext: Identifiable{
    let id = UUID()
    let content: String
    let author:String
    let date: Date
    let postItColor: Color
    
}

extension ARtext{
    static let sample = ARtext(content: "포스트잇 내용입니다 포스트잇 내용", author: "", date: .now, postItColor: .yellow)
}


#Preview {
    LibraryView()
}
