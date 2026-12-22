---
name: watchos-target
description: Add an Apple Watch app to the iOS project. Use when the user asks for a watchOS app, Apple Watch support, or a watch companion app.
---

# Apple Watch app

1. From the workspace root, run `vibecode-add-watch-target`. It adds the watchOS app target, embeds it in the iPhone app, creates `ios/WatchApp/` (Swift files there compile automatically) and the watch scheme. Do not write the target into `project.pbxproj` by hand.
2. Build the watch UI in `ios/WatchApp/` with SwiftUI for watchOS: one column, `List` and `NavigationStack`, short labels. The watch app cannot import the iPhone app's Swift files; copy shared code into `ios/WatchApp/`.
3. Leave the "Embed Watch Content" build phase as the tool wrote it. The watch app must stay in the iPhone app's `Watch/` folder; iOS does not install a watch app from `PlugIns/`. If you edited the project file near the watch target, run `vibecode-add-watch-target` again; it restores the embed phase and the watch bundle id.
4. Preview and test it with `simulator-ensure` using device `watch`, then return with device `iphone` and check the iPhone app still builds and works.
