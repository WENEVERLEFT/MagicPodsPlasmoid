import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami
import "." as Local

Item {
    id: root

    property string title: ""
    property string hint: ""
    property string doNotApplyLabel: ""
    property int value: -1
    property int doNotApplyValue: -1
    property int minimumSelected: 2
    property var options: []

    signal valueCommitted(int value)

    property int _displayValue: value
    property int draftValue: 0

    readonly property int availableValues: {
        let result = 0
        for (let i = 0; i < options.length; ++i) {
            result |= options[i].value
        }
        return result
    }

    readonly property var selectedOptions: {
        if (_displayValue === doNotApplyValue) {
            return []
        }
        return options.filter(function(option) {
            return (_displayValue & option.value) !== 0
        })
    }

    implicitWidth: selectButton.implicitWidth
    implicitHeight: selectButton.implicitHeight

    onValueChanged: _displayValue = value

    function selectedCount(selectedValue) {
        return options.filter(function(option) {
            return (selectedValue & option.value) !== 0
        }).length
    }

    function isValid(selectedValue) {
        const count = selectedCount(selectedValue)
        return count === 0 || count >= minimumSelected
    }

    function setOption(optionValue, checked) {
        draftValue = (checked
            ? (draftValue | optionValue)
            : (draftValue & ~optionValue)) & availableValues
    }

    PlasmaComponents.Button {
        id: selectButton
        anchors.fill: parent
        onClicked: {
            root.draftValue = root._displayValue === root.doNotApplyValue
                ? 0
                : (root._displayValue & root.availableValues)
            selectPopup.open()
        }

        contentItem: RowLayout {
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents.Label {
                visible: root.selectedOptions.length === 0
                text: root.doNotApplyLabel
                elide: Text.ElideRight
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
            }

            Item {
                visible: root.selectedOptions.length > 0
                Layout.fillWidth: true
            }

            Repeater {
                model: root.selectedOptions
                delegate: Kirigami.Icon {
                    required property var modelData
                    Layout.preferredWidth: 18
                    Layout.preferredHeight: 18
                    source: modelData.icon
                }
            }

            Item {
                visible: root.selectedOptions.length > 0
                Layout.fillWidth: true
            }
        }
    }

    PlasmaComponents.Popup {
        id: selectPopup
        x: Math.min(0, root.width - width)
        y: root.height + Kirigami.Units.smallSpacing
        width: Math.max(Kirigami.Units.gridUnit * 14, root.width)
        modal: true
        focus: true
        closePolicy: PlasmaComponents.Popup.CloseOnEscape | PlasmaComponents.Popup.CloseOnPressOutside
        padding: Kirigami.Units.largeSpacing

        contentItem: ColumnLayout {
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Heading {
                level: 4
                visible: root.title !== ""
                text: root.title
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            PlasmaComponents.Label {
                visible: root.hint !== ""
                text: root.hint
                opacity: 0.75
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            Repeater {
                model: root.options
                delegate: RowLayout {
                    id: optionRow
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing

                    PlasmaComponents.CheckBox {
                        checked: (root.draftValue & optionRow.modelData.value) !== 0
                        onToggled: root.setOption(optionRow.modelData.value, checked)
                    }

                    Kirigami.Icon {
                        Layout.preferredWidth: 18
                        Layout.preferredHeight: 18
                        source: optionRow.modelData.icon
                    }

                    PlasmaComponents.Label {
                        text: optionRow.modelData.label
                        Layout.fillWidth: true
                        wrapMode: Text.WordWrap
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing

                Item { Layout.fillWidth: true }

                PlasmaComponents.Button {
                    text: Local.Texts.cancel
                    onClicked: selectPopup.close()
                }

                PlasmaComponents.Button {
                    text: Local.Texts.ok
                    enabled: root.isValid(root.draftValue)
                    onClicked: {
                        const selectedValue = root.draftValue === 0
                            ? root.doNotApplyValue
                            : root.draftValue
                        root._displayValue = selectedValue
                        root.valueCommitted(selectedValue)
                        selectPopup.close()
                    }
                }
            }
        }
    }
}
