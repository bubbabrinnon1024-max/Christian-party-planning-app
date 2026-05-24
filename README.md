# Faithful Gatherings — iOS App (SwiftUI)

A clean, simple Christian event planner for iPhone. Plan church events, family
parties, and Bible studies with guest/RSVP tracking, checklists, budgets, and
scripture & prayer notes. All data is saved on-device automatically.

## What's included

```
FaithfulGatherings/
└── FaithfulGatherings/
    ├── FaithfulGatheringsApp.swift   ← app entry point
    ├── Models.swift                  ← data types + scripture verses
    ├── EventStore.swift              ← saves/loads your data on-device
    ├── Theme.swift                   ← colors, fonts, shared styles
    ├── DashboardView.swift           ← home screen (verse + gathering list)
    ├── CreateEventView.swift         ← "New Gathering" screen
    ├── EventDetailView.swift         ← a single gathering with its tabs
    └── Sections.swift                ← Guests, Checklist, Details, Budget, Faith
```

## How to run it (you need a Mac with Xcode)

1. Open **Xcode** → **File ▸ New ▸ Project…**
2. Choose **iOS ▸ App**, then click **Next**.
3. Set these options:
   - **Product Name:** `FaithfulGatherings`
   - **Interface:** SwiftUI
   - **Language:** Swift
   - Storage / other options: leave at defaults
4. Pick a folder and click **Create**.
5. In the new project, Xcode already made a file called
   `FaithfulGatheringsApp.swift` and `ContentView.swift`.
   **Delete** both (right-click ▸ Delete ▸ Move to Trash).
6. Drag all 8 `.swift` files from this `FaithfulGatherings/FaithfulGatherings`
   folder into the Xcode project navigator (the left sidebar).
   When prompted, check **"Copy items if needed"** and make sure your app
   target is checked, then click **Finish**.
7. Press the **▶ Run** button (or ⌘R). The app launches in the iPhone Simulator.

That's it — tap **+** to plan your first gathering.

## Notes

- **Saving:** Your gatherings are written to a JSON file in the app's private
  Documents folder, so they persist between launches automatically. Nothing
  leaves the device.
- **Fonts/colors:** Uses the built-in system serif (New York) for headings and
  the default sans for everything else, so there are no font files to install.
- **iPad / iCloud sync:** Not included in this version — ask and I can add an
  iPad layout or iCloud sync so your data follows you across devices.

## Tabs in each gathering

- **Guests** — add people, mark Going / pending / can't make it
- **Checklist** — to-dos with a progress bar
- **Details** — date, time, location + quick stats
- **Budget** — items with amounts and a running total
- **Scripture** — a verse for the event plus a prayer & intentions note
