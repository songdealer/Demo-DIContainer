//
//  HistoryViewModel.swift
//  DIContainer-Example
//
//  Created by MinG._. on 6/25/26.
//

//  2번 페이지 로직 — 같은 CounterStoring 을 주입받아 변경 기록을 읽어 보여준다.
//  Counter 페이지와 .shared 로 같은 store 를 공유하므로, 1번에서 누른 결과가 그대로 보인다.
//

import Foundation

final class HistoryViewModel {

    private let store: CounterStoring
    private let formatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    init(store: CounterStoring) {
        self.store = store
    }

    var isEmpty: Bool { store.history.isEmpty }
    var numberOfEvents: Int { store.history.count }

    /// 최신 기록이 위로 오도록 역순으로 노출한다.
    func event(at index: Int) -> (title: String, subtitle: String) {
        let event = store.history[store.history.count - 1 - index]
        let sign = event.delta > 0 ? "+" : ""
        return (title: "\(sign)\(event.delta)  →  \(event.value)",
                subtitle: formatter.string(from: event.at))
    }
}
