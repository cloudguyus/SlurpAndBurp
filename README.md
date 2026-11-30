# Slurp & Burp

You play a hungry hole in the ground. It has eyes, a mouth, and a wobble. Steer it around a timed round and anything smaller than the hole tips over the rim and falls in. The hole grows as it eats, so bigger things become snacks in tiers. Every level lasts two minutes. When the clock runs out, or the map is clear, the hole burps. A nibble is a tiny hic. Clearing the map is a long, low, screen-shaking burp. Then you get the percent eaten, a star rating, and your best score.

The name, shapes, and sounds are original. Props are built from boxes, spheres, cylinders, and cones. Slurps and burps are synthesized when they play. There are no ads, accounts, network calls, or purchases. Best scores stay on the device.

## Install

### Homebrew

```
brew install --cask cloudguyus/tap/slurp-and-burp
```

Upgrade with:

```
brew upgrade --cask cloudguyus/tap/slurp-and-burp
```

That command installs the `slurp-and-burp` cask from the public `cloudguyus/tap` tap. The cask puts `SlurpAndBurp.app` in Applications.

### Download

Download `SlurpAndBurp-<version>-macOS.zip` from the [releases](https://github.com/cloudguyus/SlurpAndBurp/releases) page. For version 1.0.0 the file is `SlurpAndBurp-1.0.0-macOS.zip` and the address is `https://github.com/cloudguyus/SlurpAndBurp/releases/download/v1.0.0/SlurpAndBurp-1.0.0-macOS.zip`. Unzip it, and move `SlurpAndBurp.app` to Applications.

This build is ad-hoc signed. macOS has not notarized it, because the publisher does not yet have an Apple Developer ID. The first open of a downloaded copy can say the developer cannot be verified. Right-click Slurp & Burp and choose Open.

If Gatekeeper still blocks the app, clear the download quarantine flag:

```
xattr -dr com.apple.quarantine /Applications/SlurpAndBurp.app
```

The Homebrew cask runs that same `xattr` command on `SlurpAndBurp.app` when it can.

## Levels

All ten levels are open from the start. The Next button walks them in order, and nothing is locked. Each map is bigger than the one before it, and prop footprints scale up so the hole has to grow further for the same kind of bite. A straight-line clear is meant to use most of the two minutes.

| Level | What's on the ground |
| --- | --- |
| Picnic Blanket | Grapes, cookies, napkins, plates, cupcakes, sandwiches, thermoses, coolers, and baskets |
| Kitchen Rush | Spoons, spatulas, mugs, kettles, toasters, pots, chairs, tables, and fridges |
| Backyard Bash | Balls, frisbees, gnomes, watering cans, planters, grills, bikes, and doghouses |
| City Block | Cones, hydrants, trash cans, benches, cars, trees, kiosks, and buildings |
| Beach Day | Shells, flip-flops, beach balls, pails, umbrellas, surfboards, and sandcastles |
| Playground | Blocks, jump ropes, tricycles, slides, seesaws, swings, and playhouses |
| Farmyard | Apples, eggs, hay bales, crates, wheelbarrows, tractors, silos, and barns |
| Supermarket | Cans, bottles, cereal, shopping baskets, carts, pallets, freezers, and aisles |
| Harbor | Buoys, crabs, barrels, crates, rowboats, anchors, containers, tugboats, and cranes |
| Downtown | Flyers, scooters, mailboxes, cones, taxis, buses, statues, billboards, and towers |

Picnic is the gentle one: grapes fall in immediately, and the basket is the boss. Each world's largest prop stays inedible until you have eaten a good share of the smaller stuff. Eating everything in a level is a three-star clear and a legendary burp.

Stars: under 20% is zero, 20% is one, 45% is two, 75% is three. The end-of-round score adds a small bonus for time left and 750 points for clearing the map.

## Controls

The camera sits above and behind the hole and pulls back as the hole grows.

**iPhone.** Drag anywhere on the playfield. The hole rolls in that direction, faster as the drag gets longer. Portrait and landscape both work. Swallows and the burp trigger haptics. Pause with the button in the corner. Leaving the app pauses the clock.

**Mac.** WASD or the arrow keys, and click-drag or trackpad-drag. The window is resizable. Enter full screen from the green window button or View > Enter Full Screen. Escape pauses. A trackpad gives a light haptic tick on swallows and the burp.

## Project layout

- `Sources/SlurpAndBurpCore` is the game, with no UI and no RealityKit: growth, what can be eaten, level layouts, the round, scoring, stars, and burp size.
- `Tests/SlurpAndBurpCoreTests` is XCTest for those rules.
- `App/SlurpAndBurp.xcodeproj` is one SwiftUI app with an iOS target and a macOS target. They share `App/Shared`. The 3D view is RealityKit with a virtual camera, not the device camera, so the game does not ask for camera permission.

The signing team is not set. Signing style is Automatic, so you pick your own team in Xcode.

## Run it on a Mac

1. Install Xcode 26 (the project targets iOS 18 and macOS 15, and CI builds with the Xcode that ships on the macOS 26 runner).
2. Open `App/SlurpAndBurp.xcodeproj`.
3. Wait for the local `SlurpAndBurpCore` package to resolve. It has no third-party dependencies.
4. Select the **SlurpAndBurp-macOS** scheme and **My Mac**.
5. In Signing & Capabilities, choose your Team. For a quick local run you can instead set Signing Certificate to **Sign to Run Locally**.
6. Press Run.

## Install it on an iPhone

### Free personal team

A free Apple ID can install the app on your own phone for about 7 days. After that, build and run again from Xcode.

1. On the iPhone, open Settings > Privacy & Security > Developer Mode, turn it on if the phone asks, and reboot.
2. Connect the phone and tap Trust.
3. Open the project, select the **SlurpAndBurp-iOS** scheme, and choose your iPhone as the run destination.
4. Select the SlurpAndBurp-iOS target, open Signing & Capabilities, check Automatically manage signing, and set Team to your Personal Team.
5. If Xcode says the bundle id is unavailable, change `com.cloudguyus.SlurpAndBurp` to something unique, such as `com.yourname.SlurpAndBurp`.
6. Press Run.
7. If the phone says the developer is untrusted, open Settings > General > VPN & Device Management, trust your certificate, and launch Slurp & Burp from the home screen.

### TestFlight

TestFlight needs a paid Apple Developer Program membership.

1. Select the iOS scheme and the destination **Any iOS Device (arm64)**.
2. Product > Archive.
3. In the Organizer, Distribute App > App Store Connect > Upload.
4. In App Store Connect, open the app, wait for processing, and add yourself or testers under TestFlight.
5. Testers install the TestFlight app and accept the build.

The Mac app is also published from a `v*` tag (see Publishing a Mac build). That download is ad-hoc signed. It is not a Mac App Store product.

## Tests and CI

```bash
swift test
```

That runs the core XCTest suite: growth, edibility, star and burp thresholds, level contents, the guarantee that every level can be cleared from small to large, steering, pause, and saved scores.

GitHub Actions (`.github/workflows/ci.yml`) runs those tests on a macOS 26 runner, builds the iOS simulator app, builds the Mac app, and saves simulator screenshots of Picnic, a burp, and the results card. Both app builds pass `CODE_SIGNING_ALLOWED=NO`, so CI does not need a signing team. A separate job builds the Release Mac app with the release scripts, ad-hoc signs it, zips it, and runs the cask updater against a copy of the cask. That job does not create a GitHub Release or push to the tap.

## Publishing a Mac build

Push a tag such as `v1.0.0`. The release workflow (`.github/workflows/release.yml`) runs on that tag push. It has no manual `workflow_dispatch` trigger. The version is the tag with the leading `v` removed, and `xcodebuild` receives it as `MARKETING_VERSION`, so the project file does not have to change first.

On the macOS 26 runner the job builds the `SlurpAndBurp-macOS` scheme in Release with no signing team, then ad-hoc signs `SlurpAndBurp.app` with `codesign --sign -`. The GitHub Release for the tag gets:

- `SlurpAndBurp-<version>-macOS.zip`, which contains `SlurpAndBurp.app`
- `SlurpAndBurp-<version>-macOS.zip.sha256`

It then replaces the `version "..."` and `sha256 "..."` lines in `Casks/slurp-and-burp.rb` on `cloudguyus/homebrew-tap` and commits that change. The cask token is `slurp-and-burp`. Its download URL stays `https://github.com/cloudguyus/SlurpAndBurp/releases/download/v#{version}/SlurpAndBurp-#{version}-macOS.zip`. The tap's placeholder is `version "1.0.0"` and a `sha256` of 64 zeros. Tag `v1.0.0` still updates the cask, because the checksum changes.

`HOMEBREW_TAP_TOKEN` has to be a GitHub secret on this repository that can push to `cloudguyus/homebrew-tap` `main`. Merge the tap cask onto `main` before the first tag. The workflow does not create `Casks/slurp-and-burp.rb`.
