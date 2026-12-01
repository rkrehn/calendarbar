# CalendarBar

I hate the native calendar app on MacOS because it takes some time to load and doesn't offer any huge benefits for doing so. Likewise, clicking the date on the top-right of your screen doesn't open a calendar like Windows. CalendarBar is a simple menu bar calendar for macOS. Click the calendar icon in your menu bar to see your week or month at a glance, with your events from the macOS Calendar app and it opens instantly.

<img width="1852" height="1338" alt="image" src="https://github.com/user-attachments/assets/9edc0fa7-09d1-4874-a092-20cd341ffbd5" />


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

You only need Apple's free command-line tools, not Xcode.

1. If you don't have the command-line tools, install them first:

```bash
   xcode-select --install
```

2. Download the code. Either click **Code › Download ZIP** at the top of this page and unzip it, or clone it:

```bash
   git clone https://github.com/rkrehn/calendarbar.git
```

3. Open Terminal in that folder, then build and install the app:

```bash
   cd calendarbar
   chmod +x build.sh
   ./build.sh install
```

4. When macOS asks, choose **Allow Full Access** to your calendars.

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

## Privacy

CalendarBar only **reads** your events through Apple's EventKit framework. It never changes your calendars, and it doesn't send data anywhere or connect to the internet. Your events stay on your Mac.

To revoke access, go to **System Settings › Privacy & Security › Calendars**.

## Troubleshooting

**No events appear.** Check that CalendarBar has **Full Access** under System Settings › Privacy & Security › Calendars, then click ⟳.

**Access was denied by mistake.** Turn access back on in the same settings page, then quit and reopen CalendarBar.

**A calendar is missing.** CalendarBar shows the calendars the Calendar app shows. Make sure the account is added and turned on in Calendar.app.

## License

MIT. See [LICENSE](LICENSE).

## Donate

[Donate via PayPal](https://www.paypal.com/donate/?hosted_button_id=E67KQM3NRZE6W)
