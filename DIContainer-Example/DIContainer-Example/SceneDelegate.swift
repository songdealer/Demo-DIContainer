//
//  SceneDelegate.swift
//  DIContainer-Example
//
//  Created by MinG._. on 6/25/26.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    /// 씬이 사는 동안 Composition Root 를 보관한다 (해제되면 페이지 팩토리가 사라지므로).
    private var compositionRoot: CompositionRoot?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        // 여기서만 컨테이너를 조립한다. 첫 화면은 Composition Root 가 만들어 준다.
        let root = CompositionRoot()
        
        let nav = UINavigationController(rootViewController: root.makeCounterViewController())

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = nav
        window.makeKeyAndVisible()
        
        self.window = window
        self.compositionRoot = root
    }

    func sceneDidDisconnect(_ scene: UIScene) {}
    func sceneDidBecomeActive(_ scene: UIScene) {}
    func sceneWillResignActive(_ scene: UIScene) {}
    func sceneWillEnterForeground(_ scene: UIScene) {}
    func sceneDidEnterBackground(_ scene: UIScene) {}
}
