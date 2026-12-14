import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents

Item {
    id: root
    property string text: ""
    property string tooltip: ""
    property real labelOpacity: 1.0
    property bool bold: false

    Layout.fillWidth: true
    implicitWidth: label.implicitWidth
    implicitHeight: label.implicitHeight

    PlasmaComponents.Label {
        id: label
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: root.text
        font.bold: root.bold
        opacity: root.labelOpacity
        wrapMode: Text.WordWrap
    }

    MouseArea {
        anchors.fill: parent
        enabled: root.tooltip.length > 0
        hoverEnabled: true
        acceptedButtons: Qt.NoButton

        PlasmaComponents.ToolTip.visible: containsMouse && root.tooltip.length > 0
        PlasmaComponents.ToolTip.text: root.tooltip
        PlasmaComponents.ToolTip.delay: 250
    }
}
