import SpriteKit

/// Base for all scenes: resize-fill, centred origin, safe-area aware.
class BaseScene: SKScene {
    let insets: UIEdgeInsets

    init(size: CGSize, insets: UIEdgeInsets) {
        self.insets = insets
        super.init(size: size)
        // Scene size always matches the view's aspect ratio (see SceneRouter), so nothing is cropped.
        scaleMode = .aspectFill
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

    /// Scene size in "layout points". On iPad the scene is smaller than the view and scaled up,
    /// so the whole interface grows uniformly instead of looking tiny.
    private var size: CGSize {
        let b = view?.bounds.size ?? CGSize(width: 390, height: 844)
        return CGSize(width: b.width / Display.uiScale, height: b.height / Display.uiScale)
    }
    private var insets: UIEdgeInsets {
        let i = view?.safeAreaInsets ?? .zero
        let k = Display.uiScale
        return UIEdgeInsets(top: i.top / k, left: i.left / k, bottom: i.bottom / k, right: i.right / k)
    }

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
