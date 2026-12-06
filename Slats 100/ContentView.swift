
import SwiftUI
import SpriteKit

// SLATS! Build 7
// Swift version of Pythonista 3 game
// Text-only start and restart controls

private let LINE_LENGTH: CGFloat = 25.0
private let HIT_DISTANCE: CGFloat = 20.0

private let DIRECTIONS: [(CGFloat, CGFloat)] = [
    (1, -1), (-1, -1),
    (1, 1), (-1, 1),
    (1, 0), (-1, 0),
    (0, 1), (0, -1)
]

// MARK: - Slat

private final class Slat {

    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var growthSpeed: CGFloat

    init(
        x: CGFloat,
        y: CGFloat,
        size: CGFloat = 0.0,
        growthSpeed: CGFloat = 1.0
    ) {
        self.x = x
        self.y = y
        self.size = size
        self.growthSpeed = growthSpeed
    }
}

// MARK: - Slats Game

final class SlatsGame: SKScene {

    private enum Screen {
        case start
        case game
        case gameover
    }

    private var screen: Screen = .start

    private var score = 0
    private var slats: [Slat] = []

    private var lastUpdate: TimeInterval?

    private var startTextArea: CGRect?
    private var restartTextArea: CGRect?

    private let drawingLayer = SKNode()
    private let textLayer = SKNode()

    // MARK: - Setup

    override func didMove(to view: SKView) {

        backgroundColor = .black

        removeAllChildren()

        addChild(drawingLayer)
        addChild(textLayer)

        isUserInteractionEnabled = true

        drawStartScreen()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        redraw()
    }

    // MARK: - Drawing

    private func redraw() {

        drawingLayer.removeAllChildren()
        textLayer.removeAllChildren()

        switch screen {

        case .start:
            drawStartScreen()

        case .game:
            drawGame()

        case .gameover:
            drawGameoverScreen()
        }
    }

    private func drawStartScreen() {

        textLayer.removeAllChildren()

        let cx = size.width / 2
        let cy = size.height / 2

        drawText(
            "SLATS",
            fontName: "Helvetica-Bold",
            fontSize: 42,
            x: cx,
            y: cy + 45
        )

        drawText(
            "Tap to Start",
            fontName: "Helvetica",
            fontSize: 21,
            x: cx,
            y: cy - 25
        )

        startTextArea = CGRect(
            x: cx - 90,
            y: cy - 46,
            width: 180,
            height: 42
        )
    }

    private func drawGameoverScreen() {

        textLayer.removeAllChildren()

        let cx = size.width / 2
        let cy = size.height / 2

        drawText(
            "GAME OVER",
            fontName: "Helvetica-Bold",
            fontSize: 36,
            x: cx,
            y: cy + 45
        )

        drawText(
            "Score: \(score)",
            fontName: "Helvetica",
            fontSize: 25,
            x: cx,
            y: cy + 5
        )

        drawText(
            "Tap to Restart",
            fontName: "Helvetica",
            fontSize: 21,
            x: cx,
            y: cy - 45
        )

        restartTextArea = CGRect(
            x: cx - 100,
            y: cy - 66,
            width: 200,
            height: 42
        )
    }

    private func drawGame() {

        drawingLayer.removeAllChildren()
        textLayer.removeAllChildren()

        let scoreLabel = SKLabelNode(
            fontNamed: "Helvetica-Bold"
        )

        scoreLabel.text = "Score: \(score)"
        scoreLabel.fontSize = 20
        scoreLabel.fontColor = .white

        scoreLabel.horizontalAlignmentMode = .left
        scoreLabel.verticalAlignmentMode = .center

        // Keep the score below the status bar (clock) by
        // offsetting it by the device's top safe-area inset.
        let topInset = view?.safeAreaInsets.top ?? 0

        scoreLabel.position = CGPoint(
            x: 18,
            y: size.height - max(topInset, 16) - 18
        )

        textLayer.addChild(scoreLabel)

        for slat in slats {
            drawSlat(slat)
        }
    }

    private func drawSlat(_ slat: Slat) {

        let path = CGMutablePath()

        for (dx, dy) in DIRECTIONS {

            let x1 = slat.x + dx * slat.size
            let y1 = slat.y + dy * slat.size

            let x2 = slat.x + dx * (
                slat.size + LINE_LENGTH
            )

            let y2 = slat.y + dy * (
                slat.size + LINE_LENGTH
            )

            path.move(
                to: CGPoint(x: x1, y: y1)
            )

            path.addLine(
                to: CGPoint(x: x2, y: y2)
            )
        }

        let shape = SKShapeNode(path: path)

        shape.strokeColor = .white
        shape.lineWidth = 2
        shape.isAntialiased = true

        drawingLayer.addChild(shape)
    }

    private func drawText(
        _ string: String,
        fontName: String,
        fontSize: CGFloat,
        x: CGFloat,
        y: CGFloat
    ) {

        let label = SKLabelNode(fontNamed: fontName)

        label.text = string
        label.fontSize = fontSize
        label.fontColor = .white

        label.horizontalAlignmentMode = .center
        label.verticalAlignmentMode = .center

        label.position = CGPoint(x: x, y: y)

        textLayer.addChild(label)
    }

    // MARK: - Touchable Text

    private func pointInsideTextArea(
        x: CGFloat,
        y: CGFloat,
        area: CGRect?
    ) -> Bool {

        guard let area = area else {
            return false
        }

        return area.contains(
            CGPoint(x: x, y: y)
        )
    }

    override func touchesBegan(
        _ touches: Set<UITouch>,
        with event: UIEvent?
    ) {

        for touch in touches {

            let location = touch.location(in: self)

            let x = location.x
            let y = location.y

            if screen == .start {

                if pointInsideTextArea(
                    x: x,
                    y: y,
                    area: startTextArea
                ) {
                    startGame()
                }

                continue
            }

            if screen == .gameover {

                if pointInsideTextArea(
                    x: x,
                    y: y,
                    area: restartTextArea
                ) {
                    screen = .start
                    restartTextArea = nil
                    redraw()
                }

                continue
            }

            if screen == .game {

                for slat in slats {

                    if touchIsOnWhitePart(
                        px: x,
                        py: y,
                        slat: slat
                    ) {

                        let newSlat = Slat(
                            x: x,
                            y: y,
                            growthSpeed: currentGrowthSpeed()
                        )

                        slats.append(newSlat)

                        score += 1

                        redraw()

                        break
                    }
                }
            }
        }
    }

    // MARK: - Game Logic

    private func startGame() {

        score = 0

        slats = [
            Slat(
                x: size.width / 2,
                y: size.height / 2,
                growthSpeed: 1.0
            )
        ]

        screen = .game

        lastUpdate = nil

        startTextArea = nil
        restartTextArea = nil

        redraw()
    }

    override func update(
        _ currentTime: TimeInterval
    ) {

        if screen != .game {
            return
        }

        guard let previous = lastUpdate else {
            lastUpdate = currentTime
            return
        }

        let dt = max(
            0.0,
            min(currentTime - previous, 0.05)
        )

        lastUpdate = currentTime

        let frameScale = CGFloat(dt * 60.0)

        for slat in slats {
            slat.size += slat.growthSpeed * frameScale
        }

        slats = slats.filter {
            !slatIsFullyOffScreen($0)
        }

        if slats.isEmpty {

            screen = .gameover

            lastUpdate = nil
            restartTextArea = nil
        }

        redraw()
    }

    private func currentGrowthSpeed() -> CGFloat {

        return 1.9 + 1.2 * (
            1.0 - exp(-CGFloat(score) * 0.03)
        )
    }

    // MARK: - Off-Screen Detection

    private func slatIsFullyOffScreen(
        _ slat: Slat
    ) -> Bool {

        let width = size.width
        let height = size.height

        for (dx, dy) in DIRECTIONS {

            let startX = slat.x + dx * slat.size
            let startY = slat.y + dy * slat.size

            let endX = slat.x + dx * (
                slat.size + LINE_LENGTH
            )

            let endY = slat.y + dy * (
                slat.size + LINE_LENGTH
            )

            let startOnScreen = (
                startX >= 0 &&
                startX <= width &&
                startY >= 0 &&
                startY <= height
            )

            let endOnScreen = (
                endX >= 0 &&
                endX <= width &&
                endY >= 0 &&
                endY <= height
            )

            if startOnScreen || endOnScreen {
                return false
            }
        }

        return true
    }

    // MARK: - Line Hit Detection

    private func touchIsOnWhitePart(
        px: CGFloat,
        py: CGFloat,
        slat: Slat
    ) -> Bool {

        for (dx, dy) in DIRECTIONS {

            let start = CGPoint(
                x: slat.x + dx * slat.size,
                y: slat.y + dy * slat.size
            )

            let end = CGPoint(
                x: slat.x + dx * (
                    slat.size + LINE_LENGTH
                ),
                y: slat.y + dy * (
                    slat.size + LINE_LENGTH
                )
            )

            if pointNearLine(
                px: px,
                py: py,
                start: start,
                end: end
            ) {
                return true
            }
        }

        return false
    }

    private func pointNearLine(
        px: CGFloat,
        py: CGFloat,
        start: CGPoint,
        end: CGPoint
    ) -> Bool {

        let sx = start.x
        let sy = start.y

        let ex = end.x
        let ey = end.y

        let ax = px - sx
        let ay = py - sy

        let cx = ex - sx
        let cy = ey - sy

        let lengthSquared = cx * cx + cy * cy

        if lengthSquared == 0 {
            return false
        }

        var parameter = (
            (ax * cx + ay * cy)
            / lengthSquared
        )

        parameter = max(
            0.0,
            min(1.0, parameter)
        )

        let closestX = sx + parameter * cx
        let closestY = sy + parameter * cy

        let dx = px - closestX
        let dy = py - closestY

        return sqrt(
            dx * dx + dy * dy
        ) < HIT_DISTANCE
    }
}

// MARK: - SwiftUI View

struct ContentView: View {

    @State private var gameScene = SlatsGame(
        size: CGSize(width: 390, height: 844)
    )

    var body: some View {

        GeometryReader { geometry in

            SpriteView(scene: gameScene)
                .onAppear {
                    gameScene.scaleMode = .resizeFill
                    gameScene.size = geometry.size
                }
                .onChange(of: geometry.size) { _, newSize in
                    gameScene.size = newSize
                }
        }
        .background(Color.black)
        .ignoresSafeArea()
    }
}

#Preview {
    ContentView()
}
