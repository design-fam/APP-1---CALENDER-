# FAMRIXY — App Store Submission Guide

Everything needed to take the app from Xcode to the App Store, in order.

---

## 1. One-time setup

1. Enrol in the [Apple Developer Program](https://developer.apple.com/programs/) (£79/year)
2. Sign in at [App Store Connect](https://appstoreconnect.apple.com)
3. In Xcode → Settings → Accounts, add the same Apple ID

## 2. Create the app record

App Store Connect → **My Apps → + → New App**:

| Field | Value |
|---|---|
| Platform | iOS |
| Name | **FAMRIXY** |
| Primary language | English (U.K.) |
| Bundle ID | `com.famrixy.app` (register it first at developer.apple.com → Identifiers if it isn't offered) |
| SKU | `famrixy-ios-001` |

## 3. Upload a build

1. In Xcode select destination **Any iOS Device (arm64)**
2. **Product → Archive**
3. Organizer → **Distribute App → App Store Connect → Upload** (accept defaults)
4. Wait ~15 minutes for processing to finish in App Store Connect

## 4. TestFlight

1. App Store Connect → your app → **TestFlight** tab
2. The uploaded build appears; answer the export-compliance prompt with
   **"Standard encryption / exempt"** (the app only uses HTTPS — this is
   already declared in the project via `ITSAppUsesNonExemptEncryption = NO`,
   so usually no prompt appears at all)
3. Add yourself under **Internal Testing** → install via the TestFlight
   app on your iPhone
4. Optional: add up to 10,000 external testers (requires a short beta
   review, usually <24h)

## 5. App Store listing

**Category:** Shopping (primary). No secondary needed.

**Name (30 chars max):**
```
FAMRIXY
```

**Subtitle (30 chars max):**
```
London Luxury Streetwear
```

**Description:**
```
FAMRIXY — born in London.

Luxury streetwear in small, numbered runs. Heavyweight fabrics,
hand-finished washes, silent branding. When a piece is gone, it is gone.

THE APP
— Shop each drop the second it goes live
— Full lookbook with fabric stories for every piece
— Save pieces to your wishlist
— Fast, secure checkout with Apple Pay, Shop Pay, Klarna, PayPal and
  all major cards
— Size guide, 21-day returns, free UK shipping over £100

DROP 1 IS LIVE. DROP 2 IS COMING.
```

**Keywords (100 chars max):**
```
streetwear,london,luxury,fashion,tee,drop,limited,menswear,womenswear,minimal
```

**Support URL:** `https://famrixy.com`
**Marketing URL (optional):** `https://famrixy.com`
**Privacy Policy URL:** `https://famrixy.com/pages/privacy-policy`

## 6. Screenshots (shot-list)

Required size: **6.9" iPhone** (1320 × 2868). Take them in the iPhone 16
Pro Max simulator — **⌘S** saves a correctly-sized PNG. Suggested set,
in this order:

1. **Home** — hero + FAMRIXY wordmark + DROP 1 IS LIVE banner
2. **Shop** — the 2-column grid, at least one SOLD OUT badge visible
3. **Product page** — SOLYX 01 with size selector and ADD TO BAG
4. **Product page zoomed** — mid pinch-zoom on a fabric close-up
5. **Bag** — 2–3 items, subtotal and CHECKOUT visible
6. **Checkout sheet** — Shopify checkout with Apple Pay button showing
7. *(Optional)* **Saved** — wishlist with a few pieces

No text overlays needed — the dark UI presents itself. Keep the set
consistent (same products throughout).

## 7. Age rating questionnaire

Answer **None / No** to every content question (violence, gambling,
medical, etc.). The result is a **4+** rating. Answers of note:
- Unrestricted web access: **No** (checkout/legal pages open specific
  URLs only)
- Gambling & contests: **No**

## 8. App Privacy section

Because the app itself collects nothing (no analytics, no tracking —
see `PrivacyInfo.xcprivacy`), and payment/shipping details are entered
in Shopify's own checkout:

- "Do you or your third-party partners collect data from this app?" →
  **Yes** (checkout collects purchase info)
- Declare: **Purchases → Purchase History**, and **Contact Info → Name,
  Email, Physical Address** — all "Used for App Functionality",
  **linked to the user**, **not used for tracking**
- Everything else: not collected

## 9. Review notes (paste into "Notes" for the reviewer)

```
FAMRIXY is the official shopping app for famrixy.com (Shopify store).

- No account is required to browse or purchase.
- Checkout is handled by Shopify's PCI-compliant checkout
  (Checkout Sheet Kit); the app never handles card data.
- If the product list is unreachable, the app shows a built-in
  offline lookbook of the current drop, clearly labelled
  "OFFLINE PREVIEW".
- Physical goods only, fulfilled by FAMRIXY (London, UK), so no
  In-App Purchase is required per guideline 3.1.3(e).
```

## 10. Submit

1. Fill in **Version Information**, attach screenshots, select the build
2. Pricing: **Free**, all territories (or UK-first if preferred)
3. **Add for Review → Submit to App Review**
4. First reviews typically take 24–48 hours. If rejected, read the
   reason in the Resolution Center — it's usually a metadata fix, not
   code.

---

### Pre-flight checklist

- [ ] Storefront token pasted in `Config.swift` (live products load)
- [ ] A real end-to-end test order placed and refunded via TestFlight
- [ ] Shopify checkout has Apple Pay enabled (Shopify admin → Settings
      → Payments → Wallets)
- [ ] Privacy policy page live at famrixy.com/pages/privacy-policy
- [ ] Version 1.0.0 (1) — matches the project settings
