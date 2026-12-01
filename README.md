<img src=".github/assets/archive-banner.png" alt="AR:chive" width="100%"/>

# AR:chive

> Display your day

현실 공간에 포스트잇과 폴라로이드를 붙여 기록을 남기고, 근처에 있는 사람과 같은 AR 공간을 공유하는 iOS 앱입니다.

Apple Developer Academy @ POSTECH 2026 Challenge 3, Team A12

<p>
  <img src="ARchive/Resources/Assets.xcassets/onboarding1.imageset/onboarding1.png" width="200"/>
  <img src="ARchive/Resources/Assets.xcassets/onboarding2.imageset/onboarding2.png" width="200"/>
  <img src="ARchive/Resources/Assets.xcassets/onboarding3.imageset/onboarding3.png" width="200"/>
</p>

## Features

- **기록 작성**: 포스트잇(텍스트 + 색상), 폴라로이드(사진 + 코멘트) 생성
- **AR 배치**: 드래그로 원하는 위치에 기록 배치, 기존 기록과 겹치는 위치는 배치 불가
- **공간 복원**: `ARWorldMap`을 저장해 앱 재실행 시 같은 위치에 기록 복원
- **공간 공유**: `MultipeerConnectivity` + ARKit Collaboration으로 근처 기기와 AR 세션 및 이미지 동기화
- **그룹핑**: 반경 50cm 내 기록을 파티클 그룹으로 묶고, 탭하면 해제
- **라이브러리**: 작성한 기록 조회, 수정, 삭제
- **온보딩**: Sign in with Apple, 닉네임 설정, 권한 안내

## Tech Stack

- SwiftUI, UIKit
- ARKit, RealityKit
- SwiftData + CloudKit
- MultipeerConnectivity
- AuthenticationServices, PhotosUI

## Requirements

- Xcode 26+
- iOS 26.0+
- ARKit 지원 실기기 (시뮬레이터에서는 AR 기능 동작 안 함)

## Getting Started

```bash
git clone https://github.com/DeveloperAcademy-POSTECH/2026-C3-A12-ARchive.git
cd 2026-C3-A12-ARchive
git checkout develop
open ARchive.xcodeproj
```

- Signing & Capabilities에서 Team을 본인 계정으로 변경해야 CloudKit, Sign in with Apple이 동작합니다.
- 공간 공유 기능은 기기 2대 이상에서 테스트할 수 있습니다.

## Project Structure

```
ARchive/
├── ARchiveApp.swift
├── Resources/
└── Sources/
    ├── AR/                 # AR 씬, 배치, WorldMap 저장/복원
    │   ├── Multipeer/      # 피어 연결, Collaboration 동기화, 이미지 동기화
    │   └── Particle/       # 근접 기록 그룹핑
    ├── Creation/           # 포스트잇, 폴라로이드 생성
    ├── Entity/
    ├── Library/            # 기록 목록, 수정, 삭제
    ├── Models/             # SwiftData 모델, DataManager
    ├── Onboarding/         # 인트로, 로그인, 닉네임, 권한
    └── ReusableComponent/
```

## Convention

**Branch**: `develop`에서 분기해 작업 후 PR로 머지

```
feat/#이슈번호-작업명
design/#이슈번호-작업명
bug/#이슈번호-작업명
```

**Commit**: `feat`, `design`, `fix`, `refactor`, `chore`, `docs`

## Team

| Jenna | Nana | Karin | Euno | Kevin | Kyeozo |
| :---: | :---: | :---: | :---: | :---: | :---: |
| [@minddoi](https://github.com/minddoi) | [@na0k1m](https://github.com/na0k1m) | - | [@jeongbaepsae](https://github.com/jeongbaepsae) | [@dongsun-kev](https://github.com/dongsun-kev) | [@Chowonkyeong](https://github.com/Chowonkyeong) |
