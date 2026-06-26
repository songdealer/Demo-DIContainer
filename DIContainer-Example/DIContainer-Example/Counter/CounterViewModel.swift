//
//  CounterViewModel.swift
//  DIContainer-Example
//
//  Created by MinG._. on 6/25/26.
//
//  카운터 화면 로직. CounterStoring "프로토콜"에만 의존(생성자 주입)한다.
//

import Foundation

protocol CounterViewModelDelegate: AnyObject {
    func counterViewModel(_ viewModel: CounterViewModel, didUpdate value: Int)
}

final class CounterViewModel {

    weak var delegate: CounterViewModelDelegate?

    private let store: CounterStoring

    init(store: CounterStoring) {
        self.store = store
    }

    var currentValue: Int { store.value }

    func increment() {
        store.increment()
        delegate?.counterViewModel(self, didUpdate: store.value)
    }

    func decrement() {
        store.decrement()
        delegate?.counterViewModel(self, didUpdate: store.value)
    }
}
