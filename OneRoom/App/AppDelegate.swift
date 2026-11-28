import UIKit
import SpriteKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        AudioManager.shared.configureSession()
        return true
    }

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "Default", sessionRole: connectingSceneSession.role)
        config.delegateClass = SceneDelegate.self
        return config
    }

    func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
        TextureFactory.purge()
    }
}

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let w = UIWindow(windowScene: windowScene)
        w.rootViewController = GameViewController()
        w.backgroundColor = Palette.navyDeep
        w.makeKeyAndVisible()
        window = w
    }

    func sceneWillResignActive(_ scene: UIScene) {
        GameSession.shared.pauseTiming()
        GameSession.shared.save()
        AudioManager.shared.pauseMusic()
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        SceneRouter.shared.view?.isPaused = false
        AudioManager.shared.configureSession()
        AudioManager.shared.resumeMusic()
        if SceneRouter.shared.isInGame { GameSession.shared.beginTiming() }
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        GameSession.shared.save()
    }
}

final class GameViewController: UIViewController {
    private var skView: SKView { view as! SKView }
    private var started = false

    override func loadView() {
        view = SKView(frame: .zero)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Palette.navyDeep
        skView.ignoresSiblingOrder = false
        skView.isMultipleTouchEnabled = false
        skView.preferredFramesPerSecond = 60
        skView.shouldCullNonVisibleNodes = true
        #if DEBUG
        skView.showsFPS = ProcessInfo.processInfo.arguments.contains("-showFPS")
        skView.showsNodeCount = ProcessInfo.processInfo.arguments.contains("-showFPS")
        #endif
        HapticManager.prepare()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard !started, view.bounds.width > 0, view.window != nil else { return }
        started = true
        let s = traitCollection.displayScale
        if traitCollection.userInterfaceIdiom == .pad {
            Display.uiScale = min(1.45, max(1, view.bounds.width / 430))
        }
        // Textures are rendered at pixel density × UI scale so they stay crisp when scaled up.
        Display.scale = (s > 0 ? s : 3) * Display.uiScale
        SceneRouter.shared.view = skView
        if ProcessInfo.processInfo.arguments.contains("-resetProgress") { GameSession.shared.resetAll() }
        if ProcessInfo.processInfo.arguments.contains("-startGame") {
            SceneRouter.shared.startGame(animated: false)
        } else {
            SceneRouter.shared.showMenu(animated: false)
        }
    }

    override var prefersStatusBarHidden: Bool { true }
    override var prefersHomeIndicatorAutoHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var preferredInterfaceOrientationForPresentation: UIInterfaceOrientation { .portrait }
}
