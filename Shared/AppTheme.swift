import SwiftUI

public enum AppTheme {
    public static let background = Color(red: 0.09, green: 0.09, blue: 0.09)
    public static let surface = Color(red: 0.133, green: 0.133, blue: 0.133)
    public static let surfaceElevated = Color(red: 0.17, green: 0.17, blue: 0.17)
    public static let tabBarBackground = Color(red: 0.125, green: 0.125, blue: 0.125)
    public static let primaryText = Color.white
    public static let secondaryText = Color(white: 0.62)
    public static let mutedText = Color(white: 0.45)
    public static let unlivedSquare = Color(white: 0.165)
    public static let widgetUnlivedDot = Color(white: 0.30)
    public static let accent = Color.white
    public static let highlightOrange = Color(red: 0.91, green: 0.42, blue: 0.22)
    public static let subtleBorder = Color.white.opacity(0.07)
}

/// Exact tombstone silhouette matching the Deadline app icon and wordmark.
public struct TombstoneShape: Shape {
    public init() {}

    public func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height

        let bodyLeft = w * 0.11
        let bodyRight = w * 0.89
        let bodyWidth = bodyRight - bodyLeft
        let archRadius = bodyWidth * 0.50
        let archCenterY = archRadius
        let baseTopY = h * 0.84
        let baseBottomY = h
        let baseTopLeft = w * 0.04
        let baseTopRight = w * 0.96
        let baseBottomLeft = 0.0
        let baseBottomRight = w
        let baseCorner: CGFloat = max(w * 0.035, 1.0)

        var path = Path()

        // Start at bottom-left of upper body (where body meets base)
        path.move(to: CGPoint(x: bodyLeft, y: baseTopY))
        // Left vertical edge up to arch spring line
        path.addLine(to: CGPoint(x: bodyLeft, y: archCenterY))
        // Semicircular arch top
        path.addArc(
            center: CGPoint(x: w * 0.5, y: archCenterY),
            radius: archRadius,
            startAngle: .degrees(180),
            endAngle: .degrees(0),
            clockwise: false
        )
        // Right vertical edge down to base
        path.addLine(to: CGPoint(x: bodyRight, y: baseTopY))

        // Right shoulder of base slab
        path.addLine(to: CGPoint(x: baseTopRight - baseCorner, y: baseTopY))
        path.addQuadCurve(
            to: CGPoint(x: baseTopRight, y: baseTopY + baseCorner),
            control: CGPoint(x: baseTopRight, y: baseTopY)
        )
        // Right slight bevel down to bottom-right
        path.addLine(to: CGPoint(x: baseBottomRight, y: baseBottomY - baseCorner))
        path.addQuadCurve(
            to: CGPoint(x: baseBottomRight - baseCorner, y: baseBottomY),
            control: CGPoint(x: baseBottomRight, y: baseBottomY)
        )
        // Bottom edge
        path.addLine(to: CGPoint(x: baseBottomLeft + baseCorner, y: baseBottomY))
        path.addQuadCurve(
            to: CGPoint(x: baseBottomLeft, y: baseBottomY - baseCorner),
            control: CGPoint(x: baseBottomLeft, y: baseBottomY)
        )
        // Left slight bevel up to base top-left
        path.addLine(to: CGPoint(x: baseTopLeft, y: baseTopY + baseCorner))
        path.addQuadCurve(
            to: CGPoint(x: baseTopLeft + baseCorner, y: baseTopY),
            control: CGPoint(x: baseTopLeft, y: baseTopY)
        )
        path.closeSubpath()

        return path
    }
}

/// Tombstone + DEADLINE wordmark used in the header, widgets, and onboarding.
public struct DeadlineWordmark: View {
    public var size: CGFloat

    public init(size: CGFloat = 21) {
        self.size = size
    }

    public var body: some View {
        HStack(spacing: size * 0.22) {
            TombstoneShape()
                .fill(AppTheme.primaryText)
                .frame(width: size * 0.82, height: size * 0.94)
                .offset(y: -size * 0.03)

            Text("DEADLINE")
                .font(.system(size: size, weight: .black, design: .default))
                .tracking(size * 0.03)
                .foregroundStyle(AppTheme.primaryText)
        }
    }
}

/// Shared top bar with left hamburger menu button and centered DEADLINE wordmark.
public struct DeadlineTopBar: View {
    public let onMenuTap: () -> Void

    public init(onMenuTap: @escaping () -> Void) {
        self.onMenuTap = onMenuTap
    }

    public var body: some View {
        ZStack {
            DeadlineWordmark(size: 21)

            HStack {
                Button(action: onMenuTap) {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(AppTheme.primaryText)
                        .frame(width: 40, height: 34)
                        .background(
                            AppTheme.surface,
                            in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .stroke(AppTheme.subtleBorder, lineWidth: 1)
                        )
                }
                .accessibilityLabel("Menu")

                Spacer()
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }
}

/// Full-width white pill CTA button matching the Deadline onboarding & setup flow.
public struct DeadlinePrimaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Color.black)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                Color.white.opacity(configuration.isPressed ? 0.85 : 1.0),
                in: Capsule()
            )
            .scaleEffect(configuration.isPressed ? 0.99 : 1.0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}
