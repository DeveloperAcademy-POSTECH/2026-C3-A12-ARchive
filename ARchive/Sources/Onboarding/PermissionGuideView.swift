//
//  PermissionGuideView.swift
//  ARchive
//
//  Created by JENNA on 6/5/26.
//

import SwiftUI
import AVFoundation
import CoreBluetooth

struct PermissionGuideView: View {
    // 이 스위치가 true가 되는 순간 부모 뷰(ARSceneView)에서 AR 카메라 ON
    @Binding var hasSeenGuide: Bool
    
    
    
    var body: some View {
        VStack {
            VStack(alignment: .leading, spacing: 32){
                Image(.logo)
                    .font(.system(size: 70))
                    .foregroundColor(.white)
                Text("실시간 AR환경을 위한 \n약관동의가 필요해요")
                    .font(Font.custom("SFProText-bold", size: 28))
                    .foregroundColor(.white)
                    .padding(.top,-10)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top,100)
            .padding(.horizontal,10)
            .padding(.bottom, 62)
            
            // 권한 세부 안내 카드
            VStack(alignment: .leading, spacing: 10) {
                
                PermissionCardRow(
                    systemIconName: "camera.fill",
                    title: "카메라 (필수)",
                    description: "현실 공간을 인식하고 AR 기록을 벽에 붙이기 위해 사용합니다."
                )
                
                PermissionCardRow(
                    systemIconName: "antenna.radiowaves.left.and.right",
                    title: "블루투스 (필수)",
                    description: "실시간으로 주변 팀원들과 동시성 공간을 연결합니다."
                )
                
            }
            
            Spacer()
            
            Text("추후에 설정 앱에서 옵션을 바꿀 수 있습니다")
                .multilineTextAlignment(.center)
                .font(Font.custom("SFProText-bold", size: 13))
                .foregroundStyle(.gray)
                .padding(.bottom, 12)
            
            
            OnboardingButton(buttonText: "시작하기") {
                withAnimation {
                    hasSeenGuide = true
                }
            }
        }
        .padding(.horizontal,20)
        .background(Color(.blackBg))
    }
}

#Preview {
    PermissionGuideView(hasSeenGuide: .constant(false))
}

