//
//  CompositionRoot.swift
//  DIContainer-Example
//
//  Created by MinG._. on 6/25/26.
//

//  Composition Root — "어떤 프로토콜에 어떤 구현을 연결할지"를 한 곳에서 결정한다.
//  이 파일만 DIContainer 를 안다(import). 화면/ViewModel 은 프로토콜만 주입받는다.
//  또한 PageFactory 를 구현해, 화면이 컨테이너를 모른 채 다음 페이지를 만들 수 있게 한다.
//

import UIKit
import DIContainer

final class CompositionRoot {

    private let container: DIContainer

    init() {
        container = DIContainer()
        registerDependencies()
    }

    private func registerDependencies() {
        // 두 화면이 같은 카운터 상태를 공유해야 하므로 .shared 로 등록한다.
        container.register(CounterStoring.self, scope: .shared) { _ in
            CounterStore()
        }
    }

    // MARK: - 화면 조립

    func makeCounterViewController() -> UIViewController {
        let viewModel = CounterViewModel(store: container.resolve(CounterStoring.self))
        return CounterViewController(viewModel: viewModel, pageFactory: self)
    }
}

// MARK: - PageFactory

extension CompositionRoot: PageFactory {
    func makeHistoryViewController() -> UIViewController {
        let viewModel = HistoryViewModel(store: container.resolve(CounterStoring.self))
        return HistoryViewController(viewModel: viewModel)
    }
}
