---
version: alpha
name: Kise
description: Private, offline money tracker for Ethiopian bank and wallet SMS. Always-dark Android app in the Kise logo's green.
colors:
  primary: "#22C55E"
  on-primary: "#000000"
  brand: "#0E7A5A"
  brand-light: "#0F8563"
  brand-deep: "#0B5E46"
  on-brand: "#FFFFFF"
  background: "#000000"
  surface: "#1C1D21"
  surface-raised: "#16181C"
  on-surface: "#F5F5F5"
  muted: "#9A9EA6"
  line: "#2A2C31"
  negative: "#EF5A5F"
  warning: "#F5A524"
typography:
  balance:
    fontFamily: Roboto
    fontSize: 44px
    fontWeight: 300
    lineHeight: 1.1
    letterSpacing: -1.6px
    fontFeature: tnum
  app-bar-title:
    fontFamily: Roboto
    fontSize: 26px
    fontWeight: 700
    letterSpacing: -0.6px
  headline-sm:
    fontFamily: Roboto
    fontSize: 24px
    fontWeight: 600
    letterSpacing: -0.4px
    fontFeature: tnum
  title-lg:
    fontFamily: Roboto
    fontSize: 22px
    fontWeight: 600
    letterSpacing: -0.2px
    fontFeature: tnum
  title-md:
    fontFamily: Roboto
    fontSize: 16px
    fontWeight: 500
    fontFeature: tnum
  body-md:
    fontFamily: Roboto
    fontSize: 14px
    fontWeight: 400
    lineHeight: 1.4
    fontFeature: tnum
  body-sm:
    fontFamily: Roboto
    fontSize: 12px
    fontWeight: 400
    lineHeight: 1.4
    fontFeature: tnum
  label-md:
    fontFamily: Roboto
    fontSize: 12px
    fontWeight: 500
    fontFeature: tnum
rounded:
  sm: 12px
  md: 22px
  lg: 28px
  full: 999px
spacing:
  xs: 4px
  sm: 8px
  md: 16px
  lg: 20px
  xl: 24px
motion:
  page:
    duration: 300ms
    timingFunction: ease-out
  press:
    duration: 120ms
    timingFunction: ease-out
components:
  balance-card:
    backgroundColor: "{colors.brand}"
    textColor: "{colors.on-brand}"
    rounded: "{rounded.lg}"
    padding: 20px
  balance-card-edge:
    backgroundColor: "{colors.brand-light}"
    textColor: "{colors.on-brand}"
  balance-card-fold:
    backgroundColor: "{colors.brand-deep}"
    textColor: "{colors.on-brand}"
  raised-control:
    backgroundColor: "{colors.surface-raised}"
    textColor: "{colors.on-surface}"
    rounded: "{rounded.md}"
  caption:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.muted}"
    typography: "{typography.body-sm}"
  divider:
    backgroundColor: "{colors.line}"
    height: 1px
  amount-out:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.negative}"
    typography: "{typography.title-md}"
  amount-in:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.primary}"
    typography: "{typography.title-md}"
  budget-warning:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.warning}"
    typography: "{typography.label-md}"
  card:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.on-surface}"
    rounded: "{rounded.md}"
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    rounded: "{rounded.md}"
    height: 52px
  chip-selected:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.on-primary}"
    rounded: "{rounded.md}"
  chip:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.on-surface}"
    rounded: "{rounded.md}"
  input:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.on-surface}"
    rounded: "{rounded.md}"
    padding: 14px
  nav-bar:
    backgroundColor: "{colors.background}"
    textColor: "{colors.on-surface}"
    height: 68px
  popup-card:
    backgroundColor: "{colors.brand}"
    textColor: "{colors.on-brand}"
    rounded: "{rounded.md}"
    padding: 16px
  popup-button:
    backgroundColor: "{colors.on-brand}"
    textColor: "{colors.brand}"
    rounded: "{rounded.sm}"
    height: 52px
---

## Overview

Kise (ኪሴ, "my pocket") reads like a caller-ID app for money: calm, black, and quick to scan.
The page is true black, content sits on charcoal cards with no outline and no shadow, and the
only large block of colour is the logo's green on the Home balance card and the pop-up card that
appears when money moves. Green means money in and "go"; red means money out and warnings.
Nothing is decorative: every colour carries meaning. Source of truth for code: `lib/ui/theme.dart`
(`Kc`, `kRadius`, `buildTheme`). Light tokens there exist only for system pickers.

## Colors

- **Brand (#0E7A5A):** the logo's green (launcher icon background). Used as a gradient
  `brand-light → brand → brand-deep` (`Kc.brand`) on the Home balance card and the pop-up card,
  always with white text (5.3:1). Nowhere else; there is no gold.
- **Primary (#22C55E):** the brand green lifted for black backgrounds (`Kc.accentDark`). Money in,
  selected chips and segments, filled buttons, FAB, progress, the selected tab's pill. Text on it is
  black (`on-primary`), never white (white is only 2.3:1).
- **Background (#000000) / Surface (#1C1D21) / Surface raised (#16181C):** page, cards, bars.
- **On-surface (#F5F5F5) / Muted (#9A9EA6) / Line (#2A2C31):** text, secondary text, hairlines.
- **Negative (#EF5A5F):** money out, over budget, errors, scam warnings.
- **Warning (#F5A524):** cautions that are not losses (near a budget limit). Not a brand colour.

## Typography

System Roboto, tabular figures in every style so amounts, dates and counts line up in columns
(do not add `fontFeatures` in widgets). The balance is light (300) and large; titles are
semibold with slight negative tracking. Section titles are sentence case. Amharic uses the same
scale.

## Layout

Single column, 16px side margin on Home, 20px inside lists and cards. Long lists use
`ListView.builder`. Touch targets are at least 48px; primary buttons are 52px tall.

## Elevation & Depth

Flat. No shadows and no elevation anywhere; depth comes from black page vs charcoal card.
One exception: the account cards on Wallets (`BankCard`, `lib/ui/bank_card.dart`) are drawn as real
bank cards in each bank's own colour, with a soft drop under them and a 3D turn as they slide; their
colours are darkened until white text passes 4.5:1 (a test checks).

## Shapes

One radius for cards, fields, chips and buttons: 22px (`kRadius`). The balance card is 28px,
dialogs and date pickers 28px, small buttons inside the pop-up 12px, pills fully round.

## Motion & Micro-interaction

Android predictive-back page transitions, ink sparkle on press. Motion is short and functional;
nothing loops or bounces. Respect reduced motion. The opening (`LaunchCover`) is the one longer piece:
on Kise green, 880ms for one thread to draw the pocket and for it to fill, 360ms for the app to open out of it, once per cold start.

## Voice & Content Strategy

Plain, short, friendly, bilingual (English and Amharic, every string in both `.arb` files).
Money first, then what and where. Never alarmist except for scam warnings.

## Components

- **Balance card** (`balance-card`): brand-green gradient, white text, net worth, monthly change
  chip, and a row of account pills (white at 14% opacity) with bank logos.
- **Cards** (`card`): charcoal `Group`, 22px radius, no outline.
- **Bottom bar** (`nav-bar`): icons on black, selected icon in a green-tinted pill with its label.
- **Pop-up card** (`popup-card`, `popup-button`): native overlay (`PopupCard.kt`,
  `res/layout/kise_popup.xml`) in the brand gradient with white text and a white "open" button.
- **Home-screen widget**: charcoal card, primary-green add button with black "+".

## Do's and Don'ts

- Do use `Kc`/theme colours; don't hard-code new hex values in widgets.
- Do keep green for money in and red for money out, consistently.
- Do keep text on primary green black, and text on brand green white.
- Don't bring back gold or any metallic gradient.
- Don't add shadows (the Wallets bank cards are the one exception), outlines on cards, or light mode as a default.
- Don't add anything that needs the network: Kise stays on the device.
