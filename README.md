# CalendarBar

I hate the native calendar app on MacOS because it takes some time to load and doesn't offer any huge benefits for doing so. LIkewise, clicking the date on the top-right of your screen doesn't open a calendar like Windows. CalendarBar is a simple menu bar calendar for macOS. Click the calendar icon in your menu bar to see your week or month at a glance, with your events from the macOS Calendar app.

## Features

- **Opens from the menu bar.** One click shows a large calendar panel; click anywhere else to close it.
- **Week view.** Opens on the current week, with each day's events in its own column.
- **Month view.** A full month grid that shows up to three events per day, plus a "+N more" count.
- **Quick navigation.** Move between weeks or months with the arrow buttons or the ← / → keys, and press **T** to jump back to today.
- **Uses your existing calendars.** Shows every account in the Calendar app (iCloud, Google, Exchange and local calendars) and updates on its own when events change.
- **Lightweight.** Runs only in the menu bar, with no Dock icon.

## Requirements

- macOS 13 (Ventura) or later
- Apple Silicon or Intel Mac

## Install

### Option A: Download the app (recommended)

1. Go to the [latest release](../../releases/latest) and download **CalendarBar.dmg** or **CalendarBar.zip**.
2. Install it:
   - **DMG:** Double-click it, then drag **CalendarBar** into the **Applications** folder in the window that opens.
   - **Zip:** Double-click it to unzip, then drag **CalendarBar.app** into your **Applications** folder.
3. Open CalendarBar from Applications. A calendar icon appears in your menu bar.
4. When macOS asks for calendar access, choose **Allow Full Access**.

The app works on both Apple Silicon and Intel Macs.

> **"CalendarBar can't be opened" or "Apple could not verify" warning?**
> macOS shows this for apps that haven't been notarized by Apple. To open it anyway:
> 1. Try to open CalendarBar once, then close the warning.
> 2. Go to **System Settings › Privacy & Security**.
> 3. Scroll down and click **Open Anyway** next to the CalendarBar message, then confirm.
>
> Or run this once in Terminal:
> ```bash
> xattr -cr /Applications/CalendarBar.app
> ```
> You only need to do this the first time.

### Option B: Build from source

See [Build from source](#build-from-source) below.

### Start at login

Go to **System Settings › General › Login Items**, click **+** and choose CalendarBar.

## Usage

| Action | How |
|---|---|
| Open the calendar | Click the calendar icon in the menu bar |
| Previous / next week or month | ← / → keys, or the arrow buttons |
| Jump to today | **T** key, or the **Today** button |
| Switch views | **Week \| Month** toggle |
| Refresh events | ⟳ button |
| Open Calendar.app | Calendar button in the header |
| Quit | ⏻ button |

## Build from source

You need Apple's Command Line Tools. If you don't have them, run:

```bash
xcode-select --install
```

Then clone the repo and build:

```bash
git clone https://github.com/YOUR-USERNAME/CalendarBar.git
cd CalendarBar
chmod +x build.sh
./build.sh install
```

`./build.sh` on its own builds the app into `build/` and launches it from there. `./build.sh install` copies it to `/Applications` as well.

> Each local build gets a new ad-hoc signature, so macOS may ask for calendar access again after you rebuild.

## Screenshot

<img width="1852" height="1338" alt="image" src="https://github.com/user-attachments/assets/9edc0fa7-09d1-4874-a092-20cd341ffbd5" />


## Privacy

CalendarBar only **reads** your events through Apple's EventKit framework. It never changes your calendars, and it doesn't send data anywhere or connect to the internet. Your events stay on your Mac.

To revoke access, go to **System Settings › Privacy & Security › Calendars**.

## Troubleshooting

**No events appear.** Check that CalendarBar has **Full Access** under System Settings › Privacy & Security › Calendars, then click ⟳.

**Access was denied by mistake.** Turn access back on in the same settings page, then quit and reopen CalendarBar.

**A calendar is missing.** CalendarBar shows the calendars the Calendar app shows. Make sure the account is added and turned on in Calendar.app.

## License

MIT. See [LICENSE](LICENSE).
