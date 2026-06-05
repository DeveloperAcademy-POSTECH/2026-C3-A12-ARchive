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
        VStack(alignment: .leading, spacing: 50) {
            Spacer()
            
            Text("ARchive를 보다 원활히 \n사용하기 위해서 약관동의가 필요합니다")
                .multilineTextAlignment(.leading)
                .font(Font.custom("SFProText-bold", size: 28))
                .foregroundStyle(.white)
//                .foregroundColor(.gray)
            
            // 권한 세부 안내 카드
            VStack(alignment: .leading, spacing: 40) {
                HStack(spacing: 15) {
                    Image(systemName: "camera.fill")
                        .font(.title)
                        .foregroundColor(.blue)
                    VStack(alignment: .leading) {
                        Text("카메라 (필수)")
                            .bold()
                            .foregroundStyle(.white)
                        Text("현실 공간을 인식하고 AR 기록을 벽에 붙이기 위해 사용합니다.")
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.leading)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
                HStack(spacing: 15) {
                    Image(systemName: "antenna.radiowaves.left.and.right")
                        .font(.title)
                        .foregroundColor(.blue)
                    VStack(alignment: .leading) {
                        Text("블루투스 (필수)")
                            .bold()
                            .foregroundStyle(.white)
                        Text("실시간으로 주변 팀원들과 동시성 공간을 연결합니다.")
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.leading)
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                }
                
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(16)
            
            Text("추후에 설정 앱에서 \n옵션을 바꿀 수 있음요")
                .multilineTextAlignment(.leading)
                .font(Font.custom("SFProText-bold", size: 28))
                .foregroundStyle(.white)
            
            Spacer()
            
            Button {
                withAnimation {
                    hasSeenGuide = true
                }
            } label: {
                Text("계속")
                    .bold()
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(14)
            }
            .padding(.horizontal)
        }
        .padding()
        .background(Color(.blackBg))
    }
}

#Preview {
    PermissionGuideView(hasSeenGuide: .constant(false))
}

