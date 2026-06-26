//
//  CounterViewController.swift
//  DIContainer-Example
//
//  Created by MinG._. on 6/25/26.
//
//  1번 페이지 — 카운터. +/- 로 값을 바꾸고, "기록 보기"로 History 페이지로 이동한다.
//  ViewModel 과 PageFactory 만 주입받고 DIContainer 는 모른다.
//

import UIKit

final class CounterViewController: UIViewController {

    private let viewModel: CounterViewModel
    private weak var pageFactory: PageFactory?

    init(viewModel: CounterViewModel, pageFactory: PageFactory) {
        self.viewModel = viewModel
        self.pageFactory = pageFactory
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - UI

    private let valueLabel = DesignSystem.bigNumberLabel()
    private let minusButton = DesignSystem.circleButton(symbol: "minus")
    private let plusButton = DesignSystem.circleButton(symbol: "plus")
    private let historyButton = DesignSystem.actionButton(title: "기록 보기")

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Counter"
        view.backgroundColor = .systemBackground
        viewModel.delegate = self
        setupUI()
        render(viewModel.currentValue)
    }

    // MARK: - Setup

    private func setupUI() {
        minusButton.addTarget(self, action: #selector(tapMinus), for: .touchUpInside)
        plusButton.addTarget(self, action: #selector(tapPlus), for: .touchUpInside)
        historyButton.addTarget(self, action: #selector(showHistory), for: .touchUpInside)

        let buttons = UIStackView(arrangedSubviews: [minusButton, plusButton])
        buttons.axis = .horizontal
        buttons.distribution = .fillEqually
        buttons.spacing = DesignSystem.Metric.spacing

        let root = UIStackView(arrangedSubviews: [valueLabel, buttons, historyButton])
        root.axis = .vertical
        root.spacing = DesignSystem.Metric.spacing * 2
        root.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(root)

        let guide = view.safeAreaLayoutGuide
        let inset = DesignSystem.Metric.inset
        NSLayoutConstraint.activate([
            root.centerYAnchor.constraint(equalTo: guide.centerYAnchor),
            root.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: inset),
            root.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -inset),
        ])
    }

    // MARK: - Actions

    @objc private func tapPlus() { viewModel.increment() }
    @objc private func tapMinus() { viewModel.decrement() }

    @objc private func showHistory() {
        guard let historyVC = pageFactory?.makeHistoryViewController() else { return }
        navigationController?.pushViewController(historyVC, animated: true)
    }

    // MARK: - Render

    private func render(_ value: Int) {
        valueLabel.text = "\(value)"
    }
}

// MARK: - CounterViewModelDelegate

extension CounterViewController: CounterViewModelDelegate {
    func counterViewModel(_ viewModel: CounterViewModel, didUpdate value: Int) {
        render(value)
    }
}
