//
//  PageFactory.swift
//  DIContainer-Example
//
//  Created by MinG._. on 6/25/26.
//
//  화면이 "다음 페이지"를 만들 때 쓰는 경계.
//  ViewController 는 DIContainer 대신 이 팩토리만 알기 때문에 컨테이너의 존재를 모른다.
//

import UIKit

protocol PageFactory: AnyObject {
    func makeHistoryViewController() -> UIViewController
}
