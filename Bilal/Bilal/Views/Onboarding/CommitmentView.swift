import SwiftUI

// MARK: - CommitmentView
//
// Production wrapper for the commitment loading screen. Surfaces V2 (planet
// horizon) by default; V1 (descending light) and V3 (beacon rays) are preserved
// as alternate treatments in CommitmentViewV1/V2/V3 + CommitmentComponents.
//
// Dependencies (already in the Bilal target):
//   Design/MinaretShape.swift
//   Design/Theme.swift
//   Views/Onboarding/CommitmentComponents.swift
//   Views/Onboarding/CommitmentViewV1/V2/V3.swift

struct CommitmentView: View {
    var onComplete: () -> Void

    var body: some View {
        CommitmentViewV2(onComplete: onComplete)
            .bilalEdgeVignette()
    }
}

// MARK: - Previews
//
// Open this file in Xcode and use the canvas picker to live-preview all three
// treatments side by side. Production onboarding uses V2 only (via CommitmentView).

#Preview("Production — V2 Planet Horizon") {
    CommitmentView(onComplete: {})
        .preferredColorScheme(.dark)
}

#Preview("V1 — Descending Light") {
    CommitmentViewV1(onComplete: {})
        .bilalEdgeVignette()
        .preferredColorScheme(.dark)
}

#Preview("V2 — Planet Horizon") {
    CommitmentViewV2(onComplete: {})
        .bilalEdgeVignette()
        .preferredColorScheme(.dark)
}

#Preview("V3 — Beacon Rays") {
    CommitmentViewV3(onComplete: {})
        .bilalEdgeVignette()
        .preferredColorScheme(.dark)
}
