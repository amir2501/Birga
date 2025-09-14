//
//  FlipEffect.swift
//  Hackaton
//
//  Created by MacBook Pro M3 on 7/29/25.
//


import SwiftUI

struct FlipEffect: GeometryEffect {
    var angle: Double
    let axis: (x: CGFloat, y: CGFloat)

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    func effectValue(size: CGSize) -> ProjectionTransform {
        let radians = angle * .pi / 180
        var transform3d = CATransform3DIdentity
        transform3d.m34 = -1/max(size.width, size.height)
        transform3d = CATransform3DRotate(transform3d, CGFloat(radians), axis.x, axis.y, 0)
        return ProjectionTransform(CATransform3DGetAffineTransform(transform3d))
    }
}

extension AnyTransition {
    static var cardFlip: AnyTransition {
        .modifier(
            active: FlipEffect(angle: 180, axis: (x: 0, y: 1)),
            identity: FlipEffect(angle: 0, axis: (x: 0, y: 1))
        )
    }
}
