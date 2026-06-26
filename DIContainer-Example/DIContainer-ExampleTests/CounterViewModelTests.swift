//
//  CounterViewModelTests.swift
//  DIContainer-ExampleTests
//
//  Created by MinG._. on 6/25/26.
//
//  가짜 store 를 주입해 ViewModel 을 단독으로 검증한다 —
//  프로토콜 기반 DI 덕분에 실제 store/컨테이너 없이 테스트가 가능하다.
//

import XCTest
@testable import DIContainer_Example

// MARK: - 테스트 더블

/// 외부 의존성 없는 가짜 store
private final class MockCounterStore: CounterStoring {
    private(set) var value = 0
    private(set) var history: [CountEvent] = []

    func increment() {
        value += 1
        history.append(CountEvent(value: value, delta: 1, at: Date()))
    }
    func decrement() {
        value -= 1
        history.append(CountEvent(value: value, delta: -1, at: Date()))
    }
}

/// delegate 로 전달된 값을 순서대로 기록하는 스파이
private final class DelegateSpy: CounterViewModelDelegate {
    private(set) var updates: [Int] = []
    func counterViewModel(_ viewModel: CounterViewModel, didUpdate value: Int) {
        updates.append(value)
    }
}

// MARK: - Tests

final class CounterViewModelTests: XCTestCase {

    func test_increment하면_currentValue가_증가한다() {
        let viewModel = CounterViewModel(store: MockCounterStore())

        viewModel.increment()

        XCTAssertEqual(viewModel.currentValue, 1)
    }

    func test_decrement하면_음수로도_내려간다() {
        let viewModel = CounterViewModel(store: MockCounterStore())

        viewModel.decrement()

        XCTAssertEqual(viewModel.currentValue, -1)
    }

    func test_증감을_섞으면_누적된_값이_나온다() {
        let viewModel = CounterViewModel(store: MockCounterStore())

        viewModel.increment()
        viewModel.increment()
        viewModel.decrement()

        XCTAssertEqual(viewModel.currentValue, 1)
    }

    func test_변경할_때마다_delegate로_새_값이_순서대로_전달된다() {
        let viewModel = CounterViewModel(store: MockCounterStore())
        let spy = DelegateSpy()
        viewModel.delegate = spy

        viewModel.increment()
        viewModel.increment()
        viewModel.decrement()

        XCTAssertEqual(spy.updates, [1, 2, 1])
    }

    func test_delegate가_nil이어도_크래시하지_않는다() {
        let viewModel = CounterViewModel(store: MockCounterStore())
        viewModel.increment()
    }
}
