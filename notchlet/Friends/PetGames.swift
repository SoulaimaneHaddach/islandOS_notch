import Foundation

@MainActor
struct PetGames {
    let first: Pet
    let second: Pet
    let ball: BallModel

    func playBall(notchWidth: Double) async {
        let side: Double = first.model.position < 0 ? -1 : 1
        let firstSpot = side * (notchWidth / 2 + 95)
        let secondSpot = side * (notchWidth / 2 + 165)
        async let secondArrives: Void = second.travel(to: secondSpot, pose: .walking)
        await first.travel(to: firstSpot, pose: .walking)
        await secondArrives
        guard !Task.isCancelled else { return }
        first.face(secondSpot)
        second.face(firstSpot)
        ball.appear(at: firstSpot + side * 16)
        try? await Task.sleep(for: .seconds(1))
        for pass in 0..<6 {
            guard !Task.isCancelled else { return }
            let isFirstKicking = pass.isMultiple(of: 2)
            async let kick: Void = (isFirstKicking ? first : second).hop()
            await ball.fly(to: isFirstKicking ? secondSpot - side * 16 : firstSpot + side * 16)
            await kick
        }
        ball.disappear()
        await celebrate()
    }

    func chase(notchWidth: Double) async {
        let start = second.model.position
        let side: Double = start < 0 ? -1 : 1
        let far = notchWidth / 2 + 165
        let near = notchWidth / 2 + 110
        await first.travel(to: start - side * 34, pose: .walking)
        guard !Task.isCancelled else { return }
        await second.hop()
        await run(leader: second, to: -side * far, chaser: first, to: -side * near)
        await run(leader: first, to: side * far, chaser: second, to: side * near)
        first.face(second.model.position)
        second.face(first.model.position)
        await celebrate()
    }

    private func run(leader: Pet, to leaderSpot: Double, chaser: Pet, to chaserSpot: Double) async {
        guard !Task.isCancelled else { return }
        async let escape: Void = leader.travel(to: leaderSpot, pose: .running)
        try? await Task.sleep(for: .seconds(0.5))
        await chaser.travel(to: chaserSpot, pose: .running)
        await escape
    }

    private func celebrate() async {
        guard !Task.isCancelled else { return }
        first.model.pose = .busy
        second.model.pose = .busy
        try? await Task.sleep(for: .seconds(2.5))
    }
}
