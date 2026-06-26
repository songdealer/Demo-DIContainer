//
//  DIContainer.swift
//  DIContainer
//
//  Created by MinG._. on 6/25/26.
//

//  직접 구현한 의존성 주입 컨테이너 모듈.
//  타입(Protocol)을 키로 팩토리를 등록하고, resolve 시점에 스코프에 맞춰 인스턴스를 돌려준다.
//  - 키: ObjectIdentifier(타입) — 문자열보다 충돌/오타에서 안전하다.
//  - 팩토리는 컨테이너를 인자로 받으므로, 의존성의 의존성도 안에서 resolve 할 수 있다.
//

import Foundation

public final class DIContainer {

    /// 등록 1건: 스코프 + 인스턴스를 만드는 팩토리
    private struct Registration {
        let scope: Scope
        let factory: (DIContainer) -> Any
    }

    private var registrations: [ObjectIdentifier: Registration] = [:]
    private var sharedInstances: [ObjectIdentifier: Any] = [:]
    /// 중첩 resolve(의존성의 의존성)와 멀티스레드 등록/해소를 함께 보호한다.
    private let lock = NSRecursiveLock()

    public init() {}

    // MARK: - 등록

    public func register<Service>(_ type: Service.Type,
                                  scope: Scope = .transient,
                                  factory: @escaping (DIContainer) -> Service) {
        lock.lock(); defer { lock.unlock() }
        registrations[ObjectIdentifier(type)] = Registration(scope: scope) { factory($0) }
    }

    // MARK: - 해소

    /// 등록된 타입을 해소한다. 미등록이면 개발 단계에서 바로 잡도록 fatalError.
    public func resolve<Service>(_ type: Service.Type) -> Service {
        guard let service = optional(type) else {
            fatalError("DIContainer: 등록되지 않은 타입을 resolve 했습니다 → \(type)")
        }
        return service
    }

    /// 등록돼 있을 때만 해소하고, 아니면 nil.
    public func optional<Service>(_ type: Service.Type) -> Service? {
        lock.lock(); defer { lock.unlock() }
        let key = ObjectIdentifier(type)
        guard let registration = registrations[key] else { return nil }

        switch registration.scope {
        case .transient:
            return registration.factory(self) as? Service
        case .shared:
            if let cached = sharedInstances[key] as? Service { return cached }
            let instance = registration.factory(self)
            sharedInstances[key] = instance
            return instance as? Service
        }
    }
}
