//
//  DIContainerTests.swift
//  DIContainerTests
//
//  Created by MinG._. on 6/25/26.
//
//  컨테이너 모듈 단독 검증 — 도메인 타입 없이, 테스트용 더블만으로 핵심 계약을 확인한다.
//

import XCTest
import DIContainer

// MARK: - 테스트용 더블 (프로토콜은 타입 내부에 중첩할 수 없어 파일 스코프에 둔다)

private protocol Greeter: AnyObject {
    func greet() -> String
}
private final class EnglishGreeter: Greeter {
    func greet() -> String { "Hello" }
}
private final class KoreanGreeter: Greeter {
    func greet() -> String { "안녕" }
}

private protocol Engine {
    var power: Int { get }
}
private final class V8: Engine {
    let power = 8
}
private protocol Car {
    var enginePower: Int { get }
}
private final class SportsCar: Car {
    private let engine: Engine
    init(engine: Engine) { self.engine = engine }
    var enginePower: Int { engine.power }
}

// MARK: - Tests

final class DIContainerTests: XCTestCase {

    func test_transient는_매번_새_인스턴스를_돌려준다() {
        let container = DIContainer()
        container.register(Greeter.self, scope: .transient) { _ in EnglishGreeter() }

        let first = container.resolve(Greeter.self)
        let second = container.resolve(Greeter.self)

        XCTAssertFalse(first === second)
    }

    func test_shared는_같은_인스턴스를_재사용한다() {
        let container = DIContainer()
        container.register(Greeter.self, scope: .shared) { _ in EnglishGreeter() }

        let first = container.resolve(Greeter.self)
        let second = container.resolve(Greeter.self)

        XCTAssertTrue(first === second)
    }

    func test_팩토리_안에서_중첩_의존성도_resolve된다() {
        let container = DIContainer()
        container.register(Engine.self, scope: .shared) { _ in V8() }
        container.register(Car.self) { resolver in
            SportsCar(engine: resolver.resolve(Engine.self))
        }

        XCTAssertEqual(container.resolve(Car.self).enginePower, 8)
    }

    func test_값타입_서비스도_등록_해소된다() {
        let container = DIContainer()
        container.register(String.self) { _ in "registered-value" }

        XCTAssertEqual(container.resolve(String.self), "registered-value")
    }

    func test_optional은_미등록_타입에_nil을_돌려준다() {
        let container = DIContainer()
        XCTAssertNil(container.optional(Greeter.self))
    }

    func test_resolve_전에_다시_등록하면_마지막_인스턴스가_된다() {
        let container = DIContainer()
        container.register(Greeter.self, scope: .shared) { _ in EnglishGreeter() }
        container.register(Greeter.self, scope: .shared) { _ in KoreanGreeter() }

        // 아직 resolve 전이라 캐시가 비어 있어 마지막 등록(Korean)이 사용된다.
        XCTAssertEqual(container.resolve(Greeter.self).greet(), "안녕")
    }

    func test_resolve_후에_다시_등록하면_첫_인스턴스가_유지된다() {
        let container = DIContainer()
        container.register(Greeter.self, scope: .shared) { _ in EnglishGreeter() }

        _ = container.resolve(Greeter.self)     // 여기서 English 인스턴스가 캐시된다.

        container.register(Greeter.self, scope: .shared) { _ in KoreanGreeter() }

        // 재등록해도 .shared 캐시가 우선이라 첫 등록(English) 인스턴스가 유지된다.
        XCTAssertEqual(container.resolve(Greeter.self).greet(), "Hello")
    }
}
