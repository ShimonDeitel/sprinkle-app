import SwiftUI

/// Ad layer. Real network (AdMob) requires the GoogleMobileAds SDK + an
/// AdMob account, which needs an owner login — so v1 ships with a
/// self-promo house-ad banner shown only to free-tier users. Swapping in
/// AdMob later means replacing `HouseBannerView` with a `GADBannerView`
/// wrapper; the `adsEnabled` gate and placement stay the same.
enum AdsManager {
    static func adsEnabled(isPro: Bool) -> Bool { !isPro }
}

/// House banner shown at the bottom of the home screen for free users.
struct HouseBannerView: View {
    var body: some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 8)
                .fill(SprinkleColor.coin.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(Image(systemName: "sparkles").foregroundStyle(SprinkleColor.coin))
            VStack(alignment: .leading, spacing: 2) {
                Text("Ad").font(.caption2).foregroundStyle(SprinkleColor.inkMuted)
                Text("Remove ads with Sprinkle Pro").font(.footnote.bold()).foregroundStyle(SprinkleColor.ink)
            }
            Spacer()
        }
        .padding(12)
        .background(SprinkleColor.panelRaised)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .frame(maxWidth: .infinity)
    }
}
