import QtQuick
import QtQuick.Shapes

// A small open-arc gauge in the manner of a lock screen complication: a value in
// the middle, a short label in the gap, nothing else. `value` is 0..1, or < 0 when unknown.
Item {
    id: root
    property real value: -1
    property string label: ""
    property string valueText: value < 0 ? "–" : Math.round(value * 100)
    property color ink: "#f5f5f7"
    property string fontFamily: "Sans Serif"
    readonly property bool known: value >= 0
    property real shown: known ? Math.max(0, Math.min(1, value)) : 0
    Behavior on shown {
        NumberAnimation {
            duration: 600
            easing.type: Easing.OutCubic
        }
    }
    implicitWidth: 64
    implicitHeight: 64
    Accessible.role: Accessible.ProgressBar
    Accessible.name: label + (known ? ", " + Math.round(value * 100) + " percent" : ", unavailable")

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Qt.rgba(1, 1, 1, 0.09)
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        readonly property real thickness: 4.5
        readonly property real arcRadius: width / 2 - 8

        ShapePath {
            strokeColor: Qt.rgba(1, 1, 1, 0.2)
            strokeWidth: 4.5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2
                radiusX: root.width / 2 - 8
                radiusY: root.height / 2 - 8
                startAngle: 135
                sweepAngle: 270
            }
        }
        ShapePath {
            strokeColor: root.ink
            strokeWidth: 4.5
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: root.width / 2
                centerY: root.height / 2
                radiusX: root.width / 2 - 8
                radiusY: root.height / 2 - 8
                startAngle: 135
                sweepAngle: Math.max(0.5, 270 * root.shown)
            }
        }
    }
    Text {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -2
        text: root.valueText
        color: root.ink
        opacity: root.known ? 1 : 0.6
        font.family: root.fontFamily
        font.pixelSize: 17
        font.weight: Font.DemiBold
        font.features: {
            "tnum": 1
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6
        text: root.label
        color: root.ink
        opacity: 0.72
        font.family: root.fontFamily
        font.pixelSize: 9
        font.weight: Font.Bold
        font.letterSpacing: 0.6
    }
}
