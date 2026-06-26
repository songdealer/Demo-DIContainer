# DIContainer-Example

[`DIContainer`](../DIContainer) 모듈을 **실제로 어떻게 쓰는지** 보여주는 간단한 2페이지 Counter 앱.

## 무엇을 보여주나

- **2개 페이지** + **View / ViewModel** 분리
  - `Counter` 페이지: +/- 로 값 변경, "기록 보기"로 이동
  - `History` 페이지: 값 변경 기록 목록
- **DIContainer 의 `.shared` 스코프** 효과: 두 페이지가 **같은 `CounterStore` 인스턴스**를 주입받는다.
  → 1번 페이지에서 누른 결과가 2번 페이지 기록에 그대로 보인다.

## DI 가 어떻게 쓰이나

| 파일 | 역할 |
|------|------|
| `CompositionRoot.swift` | **`import DIContainer` 하는 유일한 곳.** `CounterStoring` 을 `.shared` 로 등록하고 화면을 조립 |
| `Domain/CounterStore.swift` | `CounterStoring` 프로토콜 + 구현 (공유 상태) |
| `Counter/`, `History/` | 각 페이지의 View + ViewModel (프로토콜만 주입받음) |
| `PageFactory.swift` | 화면이 컨테이너를 모른 채 다음 페이지를 만드는 경계 |

```swift
// CompositionRoot.swift — 모듈을 쓰는 핵심
import DIContainer

container.register(CounterStoring.self, scope: .shared) { _ in CounterStore() }

func makeCounterViewController() -> UIViewController {
    let vm = CounterViewModel(store: container.resolve(CounterStoring.self))
    return CounterViewController(viewModel: vm, pageFactory: self)
}
```

## 의존성 흐름

```
SceneDelegate → CompositionRoot (DIContainer 보유)
                   │  resolve(CounterStoring) [.shared]
                   ├─ CounterViewController ← CounterViewModel ← CounterStoring
                   └─ HistoryViewController ← HistoryViewModel ← CounterStoring  (같은 인스턴스)
```
ViewController·ViewModel 은 `DIContainer` 를 import 하지 않는다 — 프로토콜만 주입받는다.

## 테스트

`DIContainer-ExampleTests` — 가짜 store(`MockCounterStore`)를 주입해 `CounterViewModel` 을 단독 검증한다.
프로토콜 기반 DI 덕분에 실제 store/컨테이너 없이 테스트가 가능하다는 점을 보여준다.

- 증감에 따른 `currentValue` 변화
- delegate 로 새 값이 **순서대로** 전달되는지 (`[1, 2, 1]`)
- delegate 가 nil 이어도 안전한지

```bash
xcodebuild test -scheme DIContainer-Example -destination 'platform=iOS Simulator,name=iPhone 16 Pro'
```

## 실행 방법

1. `DIContainer-Example.xcodeproj` 를 Xcode 16+ 로 연다. (로컬 패키지 `../DIContainer` 자동 연결)
2. 실행 → +/- 로 카운트 → "기록 보기"에서 변경 내역 확인.
3. 테스트: `⌘U`
