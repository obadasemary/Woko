//
//  SceneDelegate.swift
//  Woko
//
//  Created by Abdelrahman Mohamed on 30.01.2026.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    let rootViewController = UINavigationController()
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // Use this method to optionally configure and attach the UIWindow `window` to the provided UIWindowScene `scene`.
        // If using a storyboard, the `window` property will automatically be initialized and attached to the scene.
        // This delegate does not imply the connecting scene or session are new (see `application:configurationForConnectingSceneSession` instead).
        guard let windowScene = (scene as? UIWindowScene) else { return }
        registerOffline()
        
        self.window = UIWindow(windowScene: windowScene)
        
        let orderRepository = OrderRepository(networkLoader: URLSession.shared)
        let orderUseCase = OrderUseCase(orderRepository: orderRepository)
        let orderViewModel = OrderViewModel(orderUseCase: orderUseCase)
        
        self.rootViewController
            .setViewControllers(
                [ViewController(viewModel: orderViewModel)],
                animated: false
            )
        self.window?.rootViewController = self.rootViewController
        self.window?.tintColor = .black
        self.window?.makeKeyAndVisible()
    }
    
    func registerOffline() {
        let urlString = "https://api.npoint.io/b63af24a30ecf4fad015"
        let url = URL(string: urlString)!
        
        let data = Bundle.main.path(forResource: "MOCK_DATA", ofType: "json")
            .map(URL.init(fileURLWithPath:))
            .flatMap { try! Data(contentsOf: $0, options: .mappedIfSafe) }
        
        registerOfflineSupport(url: url, data: data!)
        
        URLProtocol.registerClass(OfflineHTTPStubURLProtocol.self)
    }
}

