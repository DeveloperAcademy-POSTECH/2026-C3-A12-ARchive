<div align="center">

<img src=".github/assets/archive-banner.png" alt="AR:chive — Display your day" width="100%"/>

<br/>

# AR:chive

### *Display your day*

#### 현실 공간 위에 남기는 자유로운 기록

포스트잇과 폴라로이드를 **실제 공간에 붙이고**, 다시 찾아와 꺼내보고,<br/>
**곁에 있는 친구와 함께** 같은 공간을 채워가는 AR 기록 앱

<br/>

![iOS](https://img.shields.io/badge/iOS-26.0+-000000?style=flat-square&logo=apple&logoColor=white)
![Swift](https://img.shields.io/badge/Swift-5-F05138?style=flat-square&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0D96F6?style=flat-square&logo=swift&logoColor=white)
![ARKit](https://img.shields.io/badge/ARKit-RealityKit-5856D6?style=flat-square&logo=apple&logoColor=white)
![SwiftData](https://img.shields.io/badge/SwiftData-CloudKit-34C759?style=flat-square&logo=icloud&logoColor=white)
![MultipeerConnectivity](https://img.shields.io/badge/Multipeer-Connectivity-FF9500?style=flat-square&logo=airplayaudio&logoColor=white)

<sub>Apple Developer Academy @ POSTECH · 2026 Challenge 3 · Team A12</sub>

</div>

<br/>

## ✨ Preview

<div align="center">

| 현실 공간 위에 남기는<br/>자유로운 기록 | 원하는 순간을<br/>다시 꺼내보세요 | 기억은 함께 할 때<br/>더 특별하니까 |
| :---: | :---: | :---: |
| <img src="ARchive/Resources/Assets.xcassets/onboarding1.imageset/onboarding1.png" width="220"/> | <img src="ARchive/Resources/Assets.xcassets/onboarding2.imageset/onboarding2.png" width="220"/> | <img src="ARchive/Resources/Assets.xcassets/onboarding3.imageset/onboarding3.png" width="220"/> |

</div>

<br/>

## 🧩 Features

### 📝 포스트잇 & 📸 폴라로이드 기록
- 색상을 고른 **포스트잇**에 짧은 메모를 남겨요
- 앨범이나 카메라로 고른 사진에 한 줄 코멘트를 더해 **폴라로이드**로 만들어요
- 만든 기록을 **원하는 위치로 드래그**해서 현실 공간의 벽·책상 위에 붙여요
- 이미 다른 기록이 있는 자리는 피해서 배치되도록 막아줘요

### 🗺️ 공간 기억 (ARWorldMap)
- 공간의 특징점을 `ARWorldMap`으로 저장해, **앱을 다시 켜도 같은 자리에 기록이 복원**돼요
- 매핑 상태가 충분할 때만 저장하고, 부족하면 재시도해요

### 🤝 함께 채우는 공간 (Multipeer)
- `MultipeerConnectivity` + `ARKit Collaboration`으로 **근처 친구와 같은 AR 공간을 실시간 공유**해요
- 폴라로이드 이미지도 기기 간 동기화되어 서로의 기록이 바로 보여요

### ✨ 파티클 그룹핑
- 50cm 안에 모인 기록들은 **파티클로 뭉쳐져** 하나의 그룹이 되고,
- 탭하면 다시 흩어지며 기록이 펼쳐져요

### 🗂️ 라이브러리
- 내가 남긴 포스트잇·사진을 한눈에 모아보고
- **수정**하거나 **삭제**할 수 있어요 (SwiftData + CloudKit 동기화)

### 👋 온보딩
- 인트로 슬라이드 → **Sign in with Apple** → 닉네임 설정 → 권한 안내(카메라·블루투스·로컬 네트워크)

<br/>

## 🛠 Tech Stack

| 분류 | 사용 기술 |
| --- | --- |
| **UI** | SwiftUI, UIKit (`UIViewRepresentable`) |
| **AR** | ARKit, RealityKit, ARWorldMap, Collaboration Session |
| **Data** | SwiftData, CloudKit, UserDefaults |
| **Network** | MultipeerConnectivity (Bonjour `_ar-collab`) |
| **Auth** | AuthenticationServices (Sign in with Apple) |
| **Media** | PhotosUI, AVFoundation |
| **Architecture** | MVVM + Observation / Combine |

<br/>

## 📁 Project Structure

```
ARchive
├── ARchiveApp.swift              # 앱 진입점 · SwiftData(CloudKit) 컨테이너 설정
├── Resources
│   ├── Assets.xcassets
│   └── Font                      # SF Pro Text
└── Sources
    ├── AR                        # AR 씬 · 배치 · 월드맵 저장/복원
    │   ├── ARSceneView / ARSceneViewModel / ARManager
    │   ├── ARViewContainer / AREntityFactory
    │   ├── Multipeer             # 피어 연결 · AR 협업 동기화 · 이미지 동기화
    │   └── Particle              # 근접 기록 그룹핑 & 파티클
    ├── Creation                  # 포스트잇 · 폴라로이드 생성 화면
    │   ├── Component / Model / ViewModel
    ├── Entity                    # StickyNoteEntity
    ├── Library                   # 라이브러리 · 기록 수정/삭제
    ├── Models                    # ARRecord · ARSpace · UserProfile · DataManager
    ├── Onboarding                # Intro · Login · Nickname · Permission
    └── ReusableComponent         # 메인 탭 · 공통 버튼/칩
```

<br/>

## 🚀 Getting Started

```bash
git clone -b develop https://github.com/DeveloperAcademy-POSTECH/2026-C3-A12-ARchive.git
open 2026-C3-A12-ARchive/ARchive.xcodeproj
```

> [!NOTE]
> - **Xcode 26 / iOS 26.0 이상**이 필요해요
> - AR 기능은 시뮬레이터에서 동작하지 않으니 **실기기(LiDAR 권장)**로 실행해주세요
> - CloudKit · Sign in with Apple 사용을 위해 Signing & Capabilities에서 본인 Team으로 변경이 필요해요
> - 멀티피어 기능은 **두 대 이상의 기기**가 같은 네트워크/블루투스 범위에 있어야 해요

<br/>

## 🌿 Convention

### Branch
```
main ← develop ← feat/#이슈번호-작업명
                 design/#이슈번호-작업명
                 bug/#이슈번호-작업명
```

### Commit
| Type | 설명 |
| --- | --- |
| `feat` | 새로운 기능 추가 |
| `design` / `UI` | UI·애니메이션 수정 |
| `fix` / `bug` | 버그 수정 |
| `refactor` | 코드 구조 개선 |
| `chore` | 설정, 빌드, 기타 잡무 |
| `docs` | 문서 수정 |

### Issue & PR
- 이슈 템플릿: `feature` · `design` · `bug` · `refactor` · `docs` · `other`
- PR은 `📝 개요 / 🔍 변경 사항 / 🔗 관련 이슈(Closes #번호)` 형식으로 작성해요

<br/>

## 👥 Team A12

<div align="center">

| Jenna | Nana | Karin | Euno | Kevin | Kyeozo |
| :---: | :---: | :---: | :---: | :---: | :---: |
| [@minddoi](https://github.com/minddoi) | [@na0k1m](https://github.com/na0k1m) | Karin | [@jeongbaepsae](https://github.com/jeongbaepsae) | [@dongsun-kev](https://github.com/dongsun-kev) | [@Chowonkyeong](https://github.com/Chowonkyeong) |
| 역할 | 역할 | 역할 | 역할 | 역할 | 역할 |

<br/>

<sub>© 2026 Team A12 · Apple Developer Academy @ POSTECH</sub>

</div>
