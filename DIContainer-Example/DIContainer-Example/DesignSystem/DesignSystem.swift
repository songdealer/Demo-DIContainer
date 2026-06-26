//
//  DesignSystem.swift
//  DIContainer-Example
//
//  Created by MinG._. on 6/25/26.
//
//  화면 전반에서 재사용하는 UI 토큰(폰트/여백)과 컴포넌트 팩토리.
//

import UIKit

enum DesignSystem {

    // MARK: - 토큰

    enum Font {
        static let bigNumber = UIFont.monospacedDigitSystemFont(ofSize: 72, weight: .bold)
        static let caption = UIFont.systemFont(ofSize: 14, weight: .regular)
    }

    enum Metric {
        static let spacing: CGFloat = 12
        static let inset: CGFloat = 16
    }

    // MARK: - 컴포넌트 팩토리

    /// 카운터 값 표시용 큰 숫자 라벨
    static func bigNumberLabel() -> UILabel {
        let label = UILabel()
        label.font = Font.bigNumber
        label.textAlignment = .center
        return label
    }

    static func captionLabel() -> UILabel {
        let label = UILabel()
        label.font = Font.caption
        label.textColor = .secondaryLabel
        label.numberOfLines = 0
        return label
    }

    /// +/- 원형 버튼 (SF Symbol)
    static func circleButton(symbol: String) -> UIButton {
        var config = UIButton.Configuration.tinted()
        config.image = UIImage(systemName: symbol,
                               withConfiguration: UIImage.SymbolConfiguration(pointSize: 24, weight: .bold))
        config.cornerStyle = .capsule
        config.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
        return UIButton(configuration: config)
    }

    static func actionButton(title: String) -> UIButton {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.cornerStyle = .medium
        return UIButton(configuration: config)
    }
}
