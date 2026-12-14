import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

ColumnLayout {
    id: sectionHeader
    property string text: ""
    property bool showSeparator: true

    Layout.fillWidth: true
    Layout.topMargin: showSeparator ? Kirigami.Units.smallSpacing : 0
    spacing: Kirigami.Units.smallSpacing

    Kirigami.Separator {
        visible: sectionHeader.showSeparator
        Layout.fillWidth: true
    }

    Kirigami.Heading {
        level: 4
        text: sectionHeader.text
        font.bold: true
        opacity: 0.85
        Layout.fillWidth: true
        Layout.topMargin: sectionHeader.showSeparator ? Kirigami.Units.smallSpacing : 0
    }
}
