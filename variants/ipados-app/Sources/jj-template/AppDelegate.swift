import UIKit

@main
@MainActor
final class AppDelegate: UIResponder, UIApplicationDelegate {
    /// Info.plist 由构建生成, 场景清单不含 delegate 类名; 此处代码指定 SceneDelegate.
    func application(
        _: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options _: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
}
