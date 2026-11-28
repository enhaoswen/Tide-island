pragma ComponentBehavior: Bound
import QtQuick

// The current month at a glance: month name, weekday initials and a day grid
// with today marked. Weeks start on the locale's first day.
Item {
    id: root
    property date now: new Date()
    property color ink: "#f5f5f7"
    property color highlight: "#ff453a"
    property string fontFamily: "Sans Serif"
    readonly property int year: now.getFullYear()
    readonly property int month: now.getMonth()
    readonly property int today: now.getDate()
    readonly property int firstWeekday: Qt.locale().firstDayOfWeek % 7
    readonly property int leading: (new Date(year, month, 1).getDay() - firstWeekday + 7) % 7
    readonly property int daysInMonth: new Date(year, month + 1, 0).getDate()
    readonly property int weeks: Math.ceil((leading + daysInMonth) / 7)
    readonly property real cellWidth: width / 7
    readonly property real cellHeight: Math.min(18, (height - grid.y) / Math.max(5, weeks))
    Accessible.name: Qt.formatDate(now, "MMMM yyyy")

    Text {
        id: monthLabel
        text: Qt.locale().standaloneMonthName(root.month, Locale.LongFormat).toUpperCase()
        color: root.highlight
        font.family: root.fontFamily
        font.pixelSize: 11
        font.weight: Font.Bold
        font.letterSpacing: 0.8
    }
    Row {
        id: weekdays
        y: monthLabel.height + 8
        Repeater {
            model: 7
            Text {
                required property int index
                readonly property int weekday: (root.firstWeekday + index) % 7
                width: root.cellWidth
                horizontalAlignment: Text.AlignHCenter
                text: Qt.locale().standaloneDayName(weekday, Locale.NarrowFormat)
                color: root.ink
                opacity: weekday === 0 || weekday === 6 ? 0.4 : 0.6
                font.family: root.fontFamily
                font.pixelSize: 9
                font.weight: Font.Bold
            }
        }
    }
    Grid {
        id: grid
        y: weekdays.y + weekdays.height + 4
        columns: 7
        Repeater {
            model: root.weeks * 7
            Item {
                id: cell
                required property int index
                readonly property int day: index - root.leading + 1
                readonly property bool inMonth: day >= 1 && day <= root.daysInMonth
                readonly property bool isToday: day === root.today
                readonly property int weekday: (root.firstWeekday + index) % 7
                width: root.cellWidth
                height: root.cellHeight
                Rectangle {
                    anchors.centerIn: parent
                    width: Math.min(parent.width, parent.height) + 1
                    height: width
                    radius: width / 2
                    color: root.highlight
                    visible: cell.inMonth && cell.isToday
                }
                Text {
                    anchors.centerIn: parent
                    visible: cell.inMonth
                    text: cell.day
                    color: root.ink
                    opacity: cell.isToday ? 1 : cell.day < root.today ? 0.42 : cell.weekday === 0 || cell.weekday === 6 ? 0.62 : 0.9
                    font.family: root.fontFamily
                    font.pixelSize: 10
                    font.weight: cell.isToday ? Font.Bold : Font.Medium
                    font.features: {
                        "tnum": 1
                    }
                }
            }
        }
    }
}
