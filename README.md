<p align="center"><img src="bloodcal/bloodcal.svg" width="104" alt=""></p>

# BloodCal

BloodCal is a native Linux calendar written in [Blood](https://github.com/anomalyco/blood). Plan your week, manage tasks, and open a video call from the keyboard. Use local calendars on their own or connect Google Calendar, iCloud, CalDAV, and WebCal feeds.

BloodCal is an independent fork of **[OmaCal](https://github.com/x3me/omacal)** by **Extreme Labs**. It runs without OmaCal installed.

![BloodCal month view with the selected day's agenda and upcoming events](docs/month.png)

## Get started

Install Blood 0.0.19 and the [Linux build dependencies](bloodcal/README.md#build-and-install), then run

```sh
git clone https://github.com/itsandrewtjames/bloodcal.git
cd bloodcal/bloodcal
blood pkg fetch
./build-linux
./build-tray
./install-linux
bloodcal
```

The installer uses `~/.local` by default. The [setup guide](bloodcal/README.md) covers account authorization, reminders, background sync, the command line, and importing local OmaCal data. Connected accounts require separate authorization.

## Using BloodCal

Press **T** for today, **J** or **K** to move between events, and **Shift + J** to open the selected meeting link. **F1** opens the shortcut guide. Event details and editing open over the calendar so you can keep your schedule in view.

![Event details over the calendar, using sample data](docs/event.png)

On Omarchy, the running calendar and Papercraft icon follow your desktop palette. [Preview the light theme](docs/light.png). The Linux window uses EGL and OpenGL ES. See [feature coverage and known differences](bloodcal/PARITY.md) and [M1 Max measurements](bloodcal/PROFILE.md).

### Mini agenda on Omarchy

Left-click the calendar icon in the bar to see events and due tasks for the next seven days without switching workspaces. **Join** opens the meeting link. Right-click for quick create, sync and settings. Middle-click opens the full calendar.

![BloodCal mini agenda with sample events](docs/agenda.png)

## Source layout

The [calendar application](bloodcal) and its [tray](bloodcal/tray) are written in Blood. The [graphics host](bloodcal/graphics) uses C and GLSL, and the tray has a small C callback. Shell scripts handle installation and the [Omarchy widget](bloodcal/widget) uses QML. GitHub’s [language list](https://github.com/github-linguist/linguist/blob/main/lib/linguist/languages.yml) does not currently recognize `.blood` files.

## Credits and license

Thank you to **Extreme Labs and the [OmaCal contributors](https://github.com/x3me/omacal/graphs/contributors)** for the original calendar, its keyboard-driven workflows, and the open-source foundation for this fork. BloodCal is maintained separately. The [MIT license](LICENSE) retains the original copyright notice.

The native graphics integration uses code from [Blood](https://github.com/anomalyco/blood) by Anomaly under its [MIT license](bloodcal/graphics/LICENSE).
