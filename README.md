# Demo-DIContainer

외부 라이브러리 없이 **의존성 주입(DI) 컨테이너를 직접 구현**하고, 그것을 실제 iOS 앱에서 쓰는 법까지 보여주는 학습용 데모.

DI 컨테이너의 동작 원리(등록/해소, 스코프, 중첩 의존성, 스레드 안전)를 코드로 이해하는 데 초점을 둔다.

## 구성

| 디렉토리 | 내용 |
|----------|------|
| [`DIContainer/`](DIContainer) | 직접 구현한 DI 컨테이너 **Swift Package** (`register` / `resolve` / `Scope`) |
| [`DIContainer-Example/`](DIContainer-Example) | 위 패키지를 실제로 쓰는 **2페이지 Counter 앱** (UIKit, View/ViewModel 분리) |

예제 앱은 패키지를 **로컬 경로(`../DIContainer`)로 참조**한다. 그래서 이 둘은 한 레포로 묶여 있으며, 클론 후 별도 설정 없이 바로 빌드된다.

```
Demo-DIContainer/
├── DIContainer/            # SPM 패키지 (라이브러리 + 테스트)
└── DIContainer-Example/    # 앱 (../DIContainer 로컬 참조)
```

## 빠르게 보기

```bash
# 1) 컨테이너 모듈 단독 테스트
cd DIContainer && swift test

# 2) 예제 앱 열기 — 로컬 패키지가 자동 연결됨
open DIContainer-Example/DIContainer-Example.xcodeproj
```

## 핵심 개념

- **Composition Root** — `DIContainer`를 import 하는 유일한 곳(`CompositionRoot.swift`)에서 의존성을 등록하고 화면을 조립한다. 나머지 코드는 컨테이너의 존재를 모른 채 프로토콜만 주입받는다.
- **Scope** — `.transient`(매번 새 인스턴스) / `.shared`(컨테이너 안에서 1회 생성 후 재사용).
- **중첩 의존성** — 팩토리가 컨테이너를 받아 내부에서 또 `resolve` 할 수 있다.

자세한 내용은 각 디렉토리의 README 참고:
- 컨테이너 API·설계 메모 → [`DIContainer/README.md`](DIContainer/README.md)
- 앱에서의 사용·의존성 흐름 → [`DIContainer-Example/README.md`](DIContainer-Example/README.md)

## Factory 방식과의 차이

흔히 쓰는 **Factory(직접 `make`로 조립)** 와 이 **Container(register/resolve)** 는 같은 일을 다르게 한다.
조립법을 *코드에 박느냐(Factory)* vs *데이터로 저장하느냐(Container)* 의 차이이고, 보일러플레이트 양은 비슷하다.

```swift
// Factory — 조립법이 메서드 몸체에 하드코딩됨
func makeRepository() -> Repository {
    DefaultRepository(api: dependency.api)
}

// Container — 조립법을 딕셔너리에 데이터로 저장, resolve 시점에 실행
container.register(Repository.self) { c in
    DefaultRepository(api: c.resolve(APIClient.self))
}
```

| | Factory (`make`) | Container (`register`/`resolve`) |
|---|---|---|
| 바인딩 시점 | 컴파일 타임 (코드에 고정) | 런타임 (딕셔너리에 저장) |
| 의존성 누락 | **빌드 에러** | 컴파일됨 → 실행 중 `fatalError` |
| 런타임 파라미터 | 자유 (`make(item:)`) | 어색 (`resolve`엔 인자 자리 없음) |
| 추적 | 쉬움 (cmd+click) | 어려움 (등록 위치를 IDE가 못 따라감) |
| 런타임 교체 | 코드 수정 필요 | **등록만 바꾸면 됨** (테스트 mock, feature flag) |
| 동적 해소 | 타입마다 `make` 필요 | `resolve(T.self)` 하나로 가능 |

**언제 무엇을:**
- **대부분의 앱 → Factory(Composition Root)** 가 더 안전하고 깔끔하다. 컴파일 타임에 누락이 잡히고, 그래프가 고정적이면 Container의 이점이 거의 없다.
- **Container가 값을 하는 경우** — ① Storyboard 등 **프레임워크가 객체를 대신 생성**해 생성자 주입이 불가능할 때, ② 모듈이 많아 **조립을 한 곳에 모으는 것 자체가 결합/병목**일 때, ③ 깊은 그래프에서 **밑단 하나만 교체**해 위 전체를 재조립하고 싶을 때.

> 이 레포의 `DIContainer`는 그 원리를 **학습용으로 보여주기 위한 것**이다. 실무 앱이 늘 컨테이너를 써야 한다는 뜻은 아니며, 고정적인 그래프라면 수동 Factory가 더 나은 선택일 수 있다.

## 요구 사항

- Xcode 16+
- iOS 시뮬레이터 (예제 앱 실행/테스트용)
