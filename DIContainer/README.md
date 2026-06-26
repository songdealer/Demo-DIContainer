# DIContainer

외부 라이브러리 없이 직접 구현한 **의존성 주입 컨테이너** Swift Package.

타입(Protocol)을 키로 팩토리를 등록하고, `resolve` 시점에 스코프에 맞춰 인스턴스를 돌려준다.
실제 사용 예제는 [`DIContainer-Example`](../DIContainer-Example)(간단한 Counter 앱) 참고.

## 설치 (로컬 패키지)

```swift
.package(path: "../DIContainer")
```
또는 Xcode ▸ File ▸ Add Package Dependencies… ▸ Add Local… 로 이 폴더 추가.

## API

```swift
import DIContainer

let container = DIContainer()

// 등록 — 기본 스코프는 .transient
container.register(CounterStoring.self, scope: .shared) { _ in CounterStore() }

// 의존성의 의존성: 팩토리가 컨테이너를 받아 내부에서 또 resolve
container.register(WeatherService.self) { resolver in
    LiveWeatherService(api: resolver.resolve(APIClient.self))
}

let store = container.resolve(CounterStoring.self) // 미등록이면 fatalError
let maybe = container.optional(CounterStoring.self) // 미등록이면 nil
```

### 스코프

| Scope | 의미 |
|-------|------|
| `.transient` | resolve 할 때마다 새 인스턴스 |
| `.shared` | 컨테이너 안에서 최초 1회 생성 후 재사용 (싱글톤) |

## 설계 메모

- **키는 `ObjectIdentifier(타입)`** — 문자열 키보다 오타·모듈 충돌에 안전.
- **`resolve` 는 미등록 시 `fatalError`**, 안전한 조회는 `optional(_:)` 로 분리.
- **`NSRecursiveLock`** — 팩토리 안에서 또 resolve 되는 재진입 + 멀티스레드를 함께 보호.

## 테스트

```bash
swift test
```

스코프 동작, 중첩 의존성, 값 타입 등록, 미등록 처리, 재등록 우선순위를 검증한다.
