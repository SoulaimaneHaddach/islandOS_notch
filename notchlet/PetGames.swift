import Foundation

@MainActor
struct PetGames {
    let cat: Pet
    let robot: Pet
    let ball: BallModel

    func playBall(notchWidth: Double) async {
        let side: Double = cat.model.position < 0 ? -1 : 1
        let catSpot = side * (notchWidth / 2 + 95)
        let robotSpot = side * (notchWidth / 2 + 165)
        async let robotArrives: Void = robot.travel(to: robotSpot, pose: .walking)
        await cat.travel(to: catSpot, pose: .walking)
        await robotArrives
        guard !Task.isCancelled else { return }
        cat.face(robotSpot)
        robot.face(catSpot)
        ball.appear(at: catSpot + side * 16)
        try? await Task.sleep(for: .seconds(1))
        for pass in 0..<6 {
            guard !Task.isCancelled else { return }
            let isCatKicking = pass.isMultiple(of: 2)
            async let kick: Void = (isCatKicking ? cat : robot).hop()
            await ball.fly(to: isCatKicking ? robotSpot - side * 16 : catSpot + side * 16)
            await kick
        }
        ball.disappear()
        await celebrate()
    }

    func chase(notchWidth: Double) async {
        let start = robot.model.position
        let side: Double = start < 0 ? -1 : 1
        let far = notchWidth / 2 + 165
        let near = notchWidth / 2 + 110
        await cat.travel(to: start - side * 34, pose: .walking)
        guard !Task.isCancelled else { return }
        await robot.hop()
        await run(first: robot, to: -side * far, second: cat, to: -side * near)
        await run(first: cat, to: side * far, second: robot, to: side * near)
        cat.face(robot.model.position)
        robot.face(cat.model.position)
        await celebrate()
    }

    private func run(first: Pet, to firstSpot: Double, second: Pet, to secondSpot: Double) async {
        guard !Task.isCancelled else { return }
        async let escape: Void = first.travel(to: firstSpot, pose: .running)
        try? await Task.sleep(for: .seconds(0.5))
        await second.travel(to: secondSpot, pose: .running)
        await escape
    }

    private func celebrate() async {
        guard !Task.isCancelled else { return }
        cat.model.pose = .busy
        robot.model.pose = .busy
        try? await Task.sleep(for: .seconds(2.5))
    }
}
