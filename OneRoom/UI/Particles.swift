import SpriteKit

/// Very subtle particle effects (built in code; no .sks files needed).
enum Particles {
    /// Dust motes floating in the lamplight.
    static func dust(area: CGSize, density: CGFloat = 1) -> SKEmitterNode {
        let e = SKEmitterNode()
        e.particleTexture = UIArt.dot()
        e.particleBirthRate = 2.2 * density
        e.numParticlesToEmit = 0
        e.particleLifetime = 9
        e.particleLifetimeRange = 4
        e.particlePositionRange = CGVector(dx: area.width, dy: area.height)
        e.particleSpeed = 8
        e.particleSpeedRange = 6
        e.emissionAngle = .pi / 2
        e.emissionAngleRange = .pi * 2
        e.particleAlpha = 0
        e.particleAlphaSequence = SKKeyframeSequence(keyframeValues: [0, 0.35, 0.3, 0] as [NSNumber], times: [0, 0.3, 0.7, 1])
        e.particleScale = 0.1
        e.particleScaleRange = 0.06
        e.particleColor = Palette.lampHot
        e.particleColorBlendFactor = 1
        e.particleBlendMode = .add
        e.xAcceleration = 0.4
        e.yAcceleration = -0.3
        e.advanceSimulationTime(8)
        return e
    }

    /// Warm motes pouring out of the open doorway.
    static func doorLight(width: CGFloat, height: CGFloat) -> SKEmitterNode {
        let e = SKEmitterNode()
        e.particleTexture = UIArt.dot()
        e.particleBirthRate = 26
        e.particleLifetime = 3.2
        e.particleLifetimeRange = 1.2
        e.particlePositionRange = CGVector(dx: width, dy: height)
        e.particleSpeed = 40
        e.particleSpeedRange = 25
        e.emissionAngle = -.pi * 0.62
        e.emissionAngleRange = 0.7
        e.particleAlphaSequence = SKKeyframeSequence(keyframeValues: [0, 0.7, 0] as [NSNumber], times: [0, 0.3, 1])
        e.particleScale = 0.35
        e.particleScaleRange = 0.2
        e.particleColor = Palette.lamp
        e.particleColorBlendFactor = 1
        e.particleBlendMode = .add
        return e
    }

    /// Gold sparkles for the level-complete panel.
    static func sparkles(width: CGFloat) -> SKEmitterNode {
        let e = SKEmitterNode()
        e.particleTexture = UIArt.dot()
        e.particleBirthRate = 14
        e.particleLifetime = 2.6
        e.particleLifetimeRange = 1
        e.particlePositionRange = CGVector(dx: width, dy: 200)
        e.particleSpeed = 30
        e.particleSpeedRange = 20
        e.emissionAngle = .pi / 2
        e.emissionAngleRange = 0.6
        e.particleAlphaSequence = SKKeyframeSequence(keyframeValues: [0, 0.9, 0] as [NSNumber], times: [0, 0.25, 1])
        e.particleScale = 0.16
        e.particleScaleRange = 0.1
        e.particleColor = Palette.goldLight
        e.particleColorBlendFactor = 1
        e.particleBlendMode = .add
        return e
    }

    /// One-shot burst (key pickup, box opening).
    static func burst(color: UIColor = Palette.goldLight, count: Int = 24, speed: CGFloat = 90) -> SKEmitterNode {
        let e = SKEmitterNode()
        e.particleTexture = UIArt.dot()
        e.particleBirthRate = 400
        e.numParticlesToEmit = count
        e.particleLifetime = 0.9
        e.particleLifetimeRange = 0.4
        e.particleSpeed = speed
        e.particleSpeedRange = speed * 0.6
        e.emissionAngleRange = .pi * 2
        e.particleAlphaSequence = SKKeyframeSequence(keyframeValues: [1, 0] as [NSNumber], times: [0, 1])
        e.particleScale = 0.22
        e.particleScaleRange = 0.12
        e.particleScaleSpeed = -0.15
        e.particleColor = color
        e.particleColorBlendFactor = 1
        e.particleBlendMode = .add
        e.run(.sequence([.wait(forDuration: 2), .removeFromParent()]))
        return e
    }
}
