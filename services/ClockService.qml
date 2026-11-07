import QtQuick
import Quickshell

Item {
    id: clockService

    // SystemClock ticks on each second boundary in-process (system timezone),
    // replacing the `date` process spawned every second.
    property int precision: SystemClock.Seconds

    readonly property int hour24: clock.hours
    readonly property int minutes: clock.minutes
    readonly property int seconds: clock.seconds
    readonly property int day: clock.date.getDate()
    readonly property int month: clock.date.getMonth() + 1
    readonly property int year: clock.date.getFullYear()

    readonly property string amPm: clockService.hour24 < 12 ? "AM" : "PM"
    readonly property string hours: String(clockService.hour24 % 12 === 0 ? 12 : clockService.hour24 % 12)

    readonly property int weekdayIndex: clock.date.getDay()
    readonly property string dayOfWeek: Qt.locale().dayName(clockService.weekdayIndex === 0 ? 7 : clockService.weekdayIndex, Locale.LongFormat)
    readonly property string monthName: Qt.locale().monthName(clockService.month - 1, Locale.LongFormat)

    SystemClock {
        id: clock
        precision: clockService.precision
    }
}
