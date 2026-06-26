//
//  HistoryViewController.swift
//  DIContainer-Example
//
//  Created by MinG._. on 6/25/26.
//
//  2번 페이지 — 카운터 변경 기록 목록.
//

import UIKit

final class HistoryViewController: UIViewController {

    private let viewModel: HistoryViewModel
    private let tableView = UITableView()
    private let emptyLabel = DesignSystem.captionLabel()

    init(viewModel: HistoryViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "History"
        view.backgroundColor = .systemBackground
        setupUI()
    }

    private func setupUI() {
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(tableView)

        emptyLabel.text = "아직 기록이 없습니다. 카운터를 눌러보세요."
        emptyLabel.textAlignment = .center
        emptyLabel.isHidden = !viewModel.isEmpty
        emptyLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(emptyLabel)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            emptyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }
}

// MARK: - UITableViewDataSource

extension HistoryViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfEvents
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        let event = viewModel.event(at: indexPath.row)
        var config = cell.defaultContentConfiguration()
        config.text = event.title
        config.secondaryText = event.subtitle
        cell.contentConfiguration = config
        return cell
    }
}
