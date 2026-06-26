//
//  Scope.swift
//  DIContainer
//
//  Created by MinG._. on 6/25/26.
//
//  의존성의 생명주기(스코프) 정의.
//

import Foundation

public enum Scope {
    /// resolve 할 때마다 새 인스턴스를 만든다.
    case transient
    /// 최초 1회 생성 후 컨테이너 내에서 같은 인스턴스를 재사용한다 (싱글톤).
    case shared
}
