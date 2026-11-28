import SpriteKit

/// Base for all scenes: resize-fill, centred origin, safe-area aware.
class BaseScene: SKScene {
    let insets: UIEdgeInsets

    init(size: CGSize, insets: UIEdgeInsets) {
        self.insets = insets
        super.init(size: size)
        scaleMode = .resizeFill
        anchorPoint = CGPoint(x: 0.5, y: 0.5)
        backgroundColor = Palette.navyDeep
    }

    required init?(coder aDecoder: NSCoder) { fatalError("init(coder:) is not supported") }
}

/// Central place for scene changes so transitions stay clean and consistent.
final class SceneRouter {
    static let shared = SceneRouter()
    weak var view: SKView?
    private(set) var isInGame = false
    private var transitioning = false

    private var size: CGSize { view?.bounds.size ?? CGSize(width: 390, height: 844) }
    private var insets: UIEdgeInsets { view?.safeAreaInsets ?? .zero }

    /// Scale at which world (room) textures are rendered for this screen.
    func roomTexScale() -> CGFloat {
        let fit = GameScene.roomFitScale(size: size, insets: insets)
        return min(2.2, max(0.5, fit * Display.scale * 1.25))
    }

    func showMenu(animated: Bool = true) {
        isInGame = false
        GameSession.shared.pauseTiming()
        GameSession.shared.save()
        let scene = MainMenuScene(size: size, insets: insets)
        present(scene, animated: animated)
    }

    func startGame(animated: Bool = true) {
        let p = GameSession.shared.progress
        if p.completed || !p.started { GameSession.shared.newGame(); HintManager.reset() }
        isInGame = true
        let scene = GameScene(size: size, insets: insets)
        present(scene, animated: animated)
    }

    private func present(_ scene: SKScene, animated: Bool) {
        guard let v = view, !transitioning else { return }
        if animated {
            transitioning = true
            let t = SKTransition.fade(with: Palette.navyDeep, duration: 0.8)
            t.pausesOutgoingScene = true
            v.presentScene(scene, transition: t)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.85) { [weak self] in self?.transitioning = false }
        } else {
            v.presentScene(scene)
        }
    }
}
