# Kise brand guide

Kise (ኪሴ, "my pocket") is a private money tracker that lives on the phone and never goes online.
Everything about the brand should feel like that: calm, trustworthy, local, and quietly useful.

The values below are the ones the app uses (`lib/ui/theme.dart`); `DESIGN.md` holds the same tokens
in machine-readable form.

## 1. Logo

The mark is a white pocket, with its stitched opening, inside a Kise-green circle.

| File | Use |
|---|---|
| `kise-logo.svg` | Master. Green circle, white pocket. Use wherever SVG is accepted. |
| `kise-logo-mono.svg` | White pocket alone, for placing on Kise green or a dark photo. |
| `kise-logo-1024.png`, `-512`, `-192`, `-48` | Raster copies of the master (transparent outside the circle). |
| `kise-logo-white-512.png` | Raster copy of the mono mark. |

Geometry (108-unit grid, the Android adaptive-icon grid): circle r = 54 centred; pocket from (36, 38)
to (72, 38), sides down to y = 60, curving to a point at (54, 79); stitch line from (40, 47) to
(68, 47), 2.5 units, round caps.

Rules
- Clear space: at least a quarter of the logo's width on every side.
- Smallest size: 24 px on screen, 8 mm in print. Below that use the word "Kise" alone.
- Keep the circle Kise green (#0E7A5A) and the pocket white. On a green background use the mono mark.
- Don't stretch, rotate, outline, add shadows or gradients, recolour the pocket, or put the circle on a
  busy photo.
- The wordmark is "Kise" (Latin) or "ኪሴ" (Ge'ez), set in the app font, 700 weight, next to the mark at
  the mark's height × 0.6, with a gap of half the mark's width.

## 2. Colour

| Name | Hex | RGB | Where |
|---|---|---|---|
| Kise green | `#0E7A5A` | 14, 122, 90 | Logo, light-mode primary, buttons, selected states |
| Green (dark mode) | `#22C55E` | 34, 197, 94 | Primary on the black page: buttons, selected tab, money in |
| Brand light | `#0F8563` | 15, 133, 99 | Start of the brand gradient |
| Brand deep | `#0B5E46` | 11, 94, 70 | End of the brand gradient |
| On brand | `#FFFFFF` | 255, 255, 255 | Text and icons on the brand gradient |
| Red (dark mode) | `#EF5A5F` | 239, 90, 95 | Money out, fees, over budget, errors |
| Red (light mode) | `#C62E36` | 198, 46, 54 | The same, on the light page |
| Amber | `#F5A524` | 245, 165, 36 | Warnings on dark; `#9A5B00` (154, 91, 0) on light |
| Ink | `#101814` | 16, 24, 20 | Text on light |
| Muted | `#66706B` | 102, 112, 107 | Secondary text on light |
| Page (light) | `#F1F4F2` | 241, 244, 242 | Light background |
| Card (light) | `#FFFFFF` | 255, 255, 255 | Light cards |
| Line (light) | `#E3E8E5` | 227, 232, 229 | Dividers on light |
| Page (dark) | `#000000` | 0, 0, 0 | Dark background |
| Card (dark) | `#1C1D21` | 28, 29, 33 | Dark cards |
| Raised (dark) | `#16181C` | 22, 24, 28 | Bottom bar, raised controls |
| Text (dark) | `#F5F5F5` | 245, 245, 245 | Text on dark |
| Muted (dark) | `#9A9EA6` | 154, 158, 166 | Secondary text on dark |
| Line (dark) | `#2A2C31` | 42, 44, 49 | Dividers on dark |

Meaning is fixed: green is money in and "go"; red is money out, fees and anything to fix. A figure is
never coloured for decoration. The brand gradient (light → Kise green → deep, top-left to bottom-right)
appears only on the Home balance card and the pop-up card. No gold, no metallic effects, no shadows.

Contrast: body text is at least 4.5:1 on its background in both themes; the green buttons carry
white (light) or black (dark) labels for the same reason.

## 3. Typography

One family: **Roboto** (the Android system font), which also renders Ge'ez via Noto Sans Ethiopic.
Every number uses tabular figures so columns of amounts line up.

| Style | Size / weight | Letter spacing | Use |
|---|---|---|---|
| Balance | 44 / 300 | −1.6 | The Home net-worth figure |
| App-bar title | 26 / 700 | −0.6 | Screen titles |
| Headline | 24 / 600 | −0.4 | Step and page headings |
| Title large | 22 / 600 | −0.2 | Big figures on cards |
| Title | 16 / 500 | 0 | Row titles, amounts in lists |
| Body | 14 / 400, 1.4 line height | 0 | Descriptions |
| Small | 12 / 400 | 0 | Captions, dates |
| Button | 16 / 600 | 0 | Filled buttons |

Section titles are sentence case ("Saving goals", not "SAVING GOALS"). Amounts read "1,250.00 ETB"
(Latin-script languages) or "1,250.00 ብር" (Amharic, Tigrinya); compact figures read "1.2K".

## 4. Shape and spacing

- Spacing scale: 4, 8, 12, 16, 20, 24, 32. Page side margin 16; content inside cards 16–20.
- Corner radius 22 on every card, field, sheet and button (`kRadius`); pills and avatars are full circles.
- Cards have no outline and no shadow; separation comes from the card colour against the page.
- Touch targets at least 48 × 48. Row height at least 56.
- Bottom bar: icon inside a green-tinted pill with its label beneath.

## 5. Motion

Short and functional: 150–250 ms, ease-out for things arriving, ease-in for things leaving. Motion
explains a change (a step dot growing, a sheet rising); it never decorates. Respect the phone's
"remove animations" setting.

One exception, the opening (`lib/ui/launch_animation.dart`): a Kise-green screen, in light and dark
alike, with only the logo's short line on it. A single thread leaves the line and draws the pocket, the
pocket fills, and it grows until the app inside it is the whole screen. The line never moves. It takes
about 1.2 seconds while the app loads behind it, and a tap skips it.

## 6. Voice and tone

Kise talks like a sensible friend who is good with money, not like a bank and not like a robot.

- Plain and short. "Fees this year", not "Total annual service charge expenditure".
- Say what happened and what to do next. "Message access was not given. You can allow it later in
  Settings."
- Calm about money. No guilt, no alarms, no exclamation marks. "Over by 200 ETB", not "You overspent!".
- Honest about privacy, and specific: "Kise has no internet permission", never "Your data is 100% safe".
- Buttons are verbs: "Back up now", "Turn on", "Not now".

Languages
- Write each language the way people actually speak it on the phone, never word-for-word from English.
- Amharic uses the polite እርስዎ throughout, and everyday words people already use (ባክአፕ, ፎልደር,
  ስክሪን, የፈረንጆች) over coined formal ones.
- Afaan Oromoo, Tigrinya and Somali follow the same rules. Bank and app names stay as people know them
  (CBE, Telebirr, Google Drive).
- Ethiopian calendar month names are used in each language (መስከረም, Fulbaana, …).

## 7. Don'ts

- No ads, mascots, confetti or stock photos.
- Don't use red for anything that isn't money out, a fee or a problem.
- Don't put the brand gradient on lists, buttons or backgrounds.
- Don't show the logo smaller than 24 px or on top of another logo.
