//
//  CounterStore.swift
//  DIContainer-Example
//
//  Created by MinG._. on 6/25/26.
//
//  카운터 상태와 변경 기록을 가진 도메인 저장소.
//  컨테이너에 .shared 로 등록되어 Counter 화면과 History 화면이 "같은 인스턴스"를 공유한다.
//

import Foundation

struct CountEvent {
    let value: Int      // 변경 후 값
    let delta: Int      // +1 또는 -1
    let at: Date
}

protocol CounterStoring: AnyObject {
    var value: Int { get }
    var history: [CountEvent] { get }
    func increment()
    func decrement()
}

final class CounterStore: CounterStoring {

    private(set) var value = 0
    private(set) var history: [CountEvent] = []

    func increment() { apply(delta: +1) }
    func decrement() { apply(delta: -1) }

    private func apply(delta: Int) {
        value += delta
        history.append(CountEvent(value: value, delta: delta, at: Date()))
    }
}
