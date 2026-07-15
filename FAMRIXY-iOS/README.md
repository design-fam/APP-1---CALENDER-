# FAMRIXY — iOS App

The official FAMRIXY app: dark cinematic luxury streetwear from London,
built in SwiftUI (iOS 17+) on the Shopify Storefront API, with checkout
handled by Shopify Checkout Sheet Kit (Apple Pay, Shop Pay, Klarna,
PayPal, and all major cards — fully PCI-compliant, no card data ever
touches the app).

## Requirements

- macOS with **Xcode 16 or newer**
- An iPhone or the iOS Simulator (iOS 17+)
- An [Apple Developer account](https://developer.apple.com) (free for
  running on your own device, paid for TestFlight/App Store)

## 1. Open the project

Double-click `FAMRIXY.xcodeproj`. On first open, Xcode automatically
resolves the single Swift Package dependency
(`ShopifyCheckoutSheetKit`) — give it a minute and watch the status bar.

## 2. Paste your Storefront token

The app runs immediately in **offline preview mode** (the hardcoded
Drop 1 lookbook) with no token. To connect the live store:

1. In Shopify admin, add the **Headless** sales channel (or create a
   custom app under *Settings → Apps and sales channels → Develop apps*)
2. Grant Storefront API scopes:
   `unauthenticated_read_product_listings`,
   `unauthenticated_write_checkouts`, `unauthenticated_read_checkouts`
3. Copy the **Storefront API access token** (public token, safe to ship
   in the app binary)
4. Open `FAMRIXY/Config.swift` and paste it:

```swift
static let storefrontAccessToken = "your-token-here"
```

That's the only line you need to touch.

## 3. Run in the Simulator

Select any iPhone simulator in the toolbar's device menu and press
**⌘R**. You should see the FAMRIXY wordmark fade in on black, then the
Home tab.

## 4. Run on a real iPhone

1. Select the **FAMRIXY** target → *Signing & Capabilities* tab
2. Set **Team** to your Apple Developer team (personal team works)
3. Plug in your iPhone (or use Wi-Fi debugging), pick it in the device
   menu, press **⌘R**
4. First run on a free account: on the phone, go to *Settings → General
   → VPN & Device Management* and trust your developer certificate

## 5. Archive & upload to App Store Connect

1. Select **Any iOS Device (arm64)** as the destination
2. **Product → Archive**
3. In the Organizer window: **Distribute App → App Store Connect →
   Upload**
4. Follow `APP_STORE_SUBMISSION.md` for the full TestFlight and review
   walkthrough (listing copy, privacy answers, screenshots)

## Project structure

```
FAMRIXY/
  FAMRIXYApp.swift        App entry, global theme, checkout kit config
  Config.swift            Domain, API version, Storefront token (TODO)
  PrivacyInfo.xcprivacy   Privacy manifest — no tracking
  Models/                 Product, variants, offline Drop 1 catalogue
  Services/               Storefront GraphQL client, product store,
                          bag/cart manager + checkout, wishlist
  Views/                  Root + 5 tabs, product page, size guide,
                          order-confirmed state
  Components/             Theme, buttons, shimmer, cached images, haptics
```

## Notes

- **Checkout** presents Shopify's native checkout sheet; if it ever
  fails it falls back to `SFSafariViewController` with the same URL.
  On completion the bag clears and a full-screen ORDER CONFIRMED state
  appears.
- **Bag and wishlist** persist on device between launches.
- **Portrait / iPhone / dark only** by design.
