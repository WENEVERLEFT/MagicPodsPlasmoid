import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.components as PC3
import org.kde.plasma.plasmoid
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import QtWebSockets
import "." as Local

PlasmoidItem {
    id: root
    property var infoData: ({})
    property var btAdapterData: ({})
    property var headphonesData: []

    // Global MagicPodsCore settings ("magicpods" container)
    property bool settingMicAgc: true
    property bool settingMicA2dpReset: true
    property bool settingMicKeepAlive: true
    property int settingLogLevel: 20

    readonly property var sortedHeadphones: hasHeadphones
        ? headphonesData.slice().sort(function(a, b) { return (a.name || "").localeCompare(b.name || "") })
        : []
    readonly property bool hasInfo: infoData && Object.keys(infoData).length > 0
    readonly property bool hasHeadphones: Array.isArray(headphonesData) && headphonesData.length > 0
    readonly property bool hasBtAdapter: btAdapterData && Object.keys(btAdapterData).length > 0

    readonly property var capabilities: infoData?.capabilities ?? null
    readonly property var batteryData: capabilities?.battery ?? null
    readonly property var firmwareInfoData: capabilities?.firmwareInfo ?? null
    readonly property var ancData: capabilities?.anc ?? null
    readonly property var highResolutionMicrophoneData: capabilities?.highResolutionMicrophone ?? null
    readonly property var bluetoothCodec: capabilities?.bluetoothCodec ?? null
    readonly property var earDetectionData: capabilities?.earDetection ?? null
    readonly property var conversationAwarenessData: capabilities?.conversationAwareness ?? null
    readonly property var personalizedVolumeData: capabilities?.personalizedVolume ?? null
    readonly property var digitalCrownData: capabilities?.digitalCrown ?? null
    readonly property var pressAndHoldAirPodModeData: capabilities?.pressAndHoldAirPodMode ?? null
    readonly property var pressAndHoldAirPodModeAncData: capabilities?.pressAndHoldAirPodModeAnc ?? null
    readonly property var adaptiveAudioNoiseData: capabilities?.adaptiveAudioNoise ?? null
    readonly property var ancOneAirPodData: capabilities?.ancOneAirPod ?? null
    readonly property var ancOffModeData: capabilities?.ancOffMode ?? null
    readonly property var customEqData: capabilities?.customEq ?? null
    readonly property var pressSpeedData: capabilities?.pressSpeed ?? null
    readonly property var pressAndHoldDurationData: capabilities?.pressAndHoldDuration ?? null
    readonly property var volumeSwipeData: capabilities?.volumeSwipe ?? null
    readonly property var volumeSwipeLengthData: capabilities?.volumeSwipeLength ?? null
    readonly property var endCallData: capabilities?.endCall ?? null
    readonly property var toneVolumeData: capabilities?.toneVolume ?? null
    readonly property var sleepDetectionData: capabilities?.sleepDetection ?? null
    readonly property var optimizedChargeData: capabilities?.optimizedCharge ?? null

    // Section visibility helpers
    readonly property bool hasQuickControls: highResolutionMicrophoneData !== null || bluetoothCodec !== null || conversationAwarenessData !== null
    readonly property bool hasMicSection: highResolutionMicrophoneData !== null
    readonly property bool hasSoundEqSection: customEqData !== null || personalizedVolumeData !== null || toneVolumeData !== null
    readonly property bool hasNoiseSection: adaptiveAudioNoiseData !== null || ancOneAirPodData !== null || ancOffModeData !== null
    readonly property bool hasSmartAudioSection: conversationAwarenessData !== null || earDetectionData !== null || sleepDetectionData !== null
    readonly property bool hasAudioTabContent: hasMicSection || hasSoundEqSection || hasNoiseSection || hasSmartAudioSection

    readonly property bool hasPressHoldSection: pressAndHoldAirPodModeData !== null || pressAndHoldAirPodModeAncData !== null || pressSpeedData !== null || pressAndHoldDurationData !== null
    readonly property bool hasVolumeCallsSection: volumeSwipeData !== null || volumeSwipeLengthData !== null || digitalCrownData !== null || endCallData !== null
    readonly property bool hasBatteryCareSection: optimizedChargeData !== null
    readonly property bool hasControlsTabContent: hasPressHoldSection || hasVolumeCallsSection || hasBatteryCareSection

    readonly property bool backendConnected: backend.socketState === WebSocket.Open
    readonly property bool hasConnectedDevice: backendConnected && hasInfo
    property int selectedAnc: ancData?.selected ?? 0
    readonly property var ancModes: ({ OFF: 1, TRANSPARENCY: 2, ADAPTIVE: 4, WIND: 8, ANC: 16 })
    readonly property int controlWidth: Kirigami.Units.gridUnit * 10

    readonly property bool conversationAwarenessEnabled: {
        const sel = conversationAwarenessData?.selected
        return (typeof sel === "object" && sel !== null) ? (sel.enabled ?? false) : !!sel
    }

    function currentAddress() { return infoData?.address }
    function toInteger(value) { return Math.round(value) | 0 }

    readonly property string bluetoothCodecTooltip: {
        var options = bluetoothCodec?.options || []
        var lines = []
        options.forEach(function(opt) {
            if (opt && opt.length >= 2)
                lines.push(String(opt[0]) + " — " + String(opt[1]))
        })
        return lines.join("\n")
    }

    function volumeReductionLabel(value) {
        const roundedValue = toInteger(value)
        return roundedValue === 0 ? Local.Texts.volume_reduction_off : roundedValue + "%"
    }

    function setEarDetectionField(field, value) {
        if (!earDetectionData) return
        var selected = Object.assign({}, earDetectionData.selected || {})
        selected[field] = value
        earDetectionData.selected = selected
        backend.setCapability("earDetection", currentAddress(), {
            pauseMedia: selected.pauseMedia ?? false,
            switchToSpeakers: selected.switchToSpeakers ?? false,
            lowerVolume: toInteger(selected.lowerVolume ?? 0)
        })
    }

    function setConversationAwarenessField(field, value) {
        if (!conversationAwarenessData) return
        var selected = (typeof conversationAwarenessData.selected === "object" && conversationAwarenessData.selected !== null)
            ? Object.assign({}, conversationAwarenessData.selected)
            : { enabled: !!conversationAwarenessData.selected, volume: 0 }
        selected[field] = value
        conversationAwarenessData.selected = selected
        backend.setCapability("conversationAwareness", currentAddress(), {
            enabled: selected.enabled ?? false,
            volume: toInteger(selected.volume ?? 0)
        })
    }

    function pressAndHoldModeLabel(value) {
        switch (value) {
        case 1: return Local.Texts.press_and_hold_mode_voice_assistant
        case 5: return Local.Texts.press_and_hold_mode_noise_control
        case 6: return Local.Texts.press_and_hold_mode_volume_up
        case 7: return Local.Texts.press_and_hold_mode_volume_down
        default: return String(value)
        }
    }

    function setPressAndHoldMode(side, value) {
        if (!pressAndHoldAirPodModeData) return
        var selected = Object.assign({}, pressAndHoldAirPodModeData.selected || {})
        selected[side] = value
        pressAndHoldAirPodModeData.selected = selected
        var update = {}
        update[side] = value
        backend.setCapability("pressAndHoldAirPodMode", currentAddress(), update)
    }

    function customEqValue(field) {
        const selected = customEqData?.selected
        return selected && selected[field] !== undefined ? selected[field] : 50
    }

    function sendCustomEq(field, value) {
        if (!customEqData) return
        var selected = Object.assign({}, customEqData.selected || {})
        if (field !== undefined) {
            selected[field] = value
        }
        customEqData.selected = selected
        backend.setCapability("customEq", currentAddress(), {
            enabled: selected.enabled ?? false,
            low: toInteger(selected.low ?? 50),
            mid: toInteger(selected.mid ?? 50),
            high: toInteger(selected.high ?? 50)
        })
    }

    Local.Backend {
        id: backend
        active: true
        onDataReceived: json => {
            if (!json) return

            if ("info" in json) {
                root.infoData = json.info || ({})
                root.selectedAnc = json.info?.capabilities?.anc?.selected ?? 0
            }
            if ("defaultbluetooth" in json) {
                root.btAdapterData = json.defaultbluetooth || ({})
            }
            if ("headphones" in json) {
                root.headphonesData = json.headphones || []
            }
            if (json?.settings?.magicpods) {
                const mp = json.settings.magicpods
                if (mp.aap_mic_agc !== undefined) root.settingMicAgc = !!mp.aap_mic_agc
                if (mp.aap_mic_a2dp_reset !== undefined) root.settingMicA2dpReset = !!mp.aap_mic_a2dp_reset
                if (mp.aap_mic_keep_alive !== undefined) root.settingMicKeepAlive = !!mp.aap_mic_keep_alive
                if (mp.logLevel !== undefined) root.settingLogLevel = root.toInteger(mp.logLevel)
            }
        }
    }

    function batteryAvailable(status) { return status === 2 || status === 3 }
    readonly property int trayBattery: {
        if (!batteryData) return 0
        if (batteryAvailable(batteryData?.single?.status)) return batteryData.single.battery ?? 0
        const left = batteryAvailable(batteryData?.left?.status)
        const right = batteryAvailable(batteryData?.right?.status)
        if (left && right) return Math.round(((batteryData.left.battery ?? 0) + (batteryData.right.battery ?? 0)) / 2)
        if (left) return batteryData.left.battery ?? 0
        if (right) return batteryData.right.battery ?? 0
        return 0
    }
    readonly property int trayBatteryCapped: Math.min(99, trayBattery)
    readonly property string trayTooltip: {
        if (!batteryData) {
            return Local.Texts.disconnected
        }
        var parts = []
        if (batteryAvailable(batteryData?.single?.status)) parts.push("%1: %2%".arg(Local.Texts.battery_single).arg(batteryData.single.battery ?? 0))
        if (batteryAvailable(batteryData?.left?.status)) parts.push("%1: %2%".arg(Local.Texts.battery_left).arg(batteryData.left.battery ?? 0))
        if (batteryAvailable(batteryData?.right?.status)) parts.push("%1: %2%".arg(Local.Texts.battery_right).arg(batteryData.right.battery ?? 0))
        if (batteryAvailable(batteryData?.case?.status)) parts.push("%1: %2%".arg(Local.Texts.battery_case).arg(batteryData.case.battery ?? 0))
        return parts.length ? parts.join(" ") : Local.Texts.disconnected
    }

    toolTipMainText: Plasmoid.title && Plasmoid.title.length ? Plasmoid.title : qsTr("MagicPods")
    toolTipSubText: trayTooltip
    toolTipTextFormat: Text.PlainText
    Plasmoid.status: hasConnectedDevice ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.PassiveStatus

    compactRepresentation: MouseArea {
        id: compactButton
        implicitWidth: Kirigami.Units.iconSizes.medium
        implicitHeight: implicitWidth
        onClicked: root.expanded = !root.expanded
        hoverEnabled: true

        Item {
            anchors.fill: parent

            Kirigami.Icon {
                anchors.fill: parent
                visible: root.batteryData === null
                source: Qt.resolvedUrl("../icons/logo.svg")
            }

            PlasmaComponents.Label {
                anchors.centerIn: parent
                visible: root.batteryData !== null
                text: root.trayBatteryCapped
                font.family: "monospace"
                font.pixelSize: 20
                color: Kirigami.Theme.textColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    fullRepresentation: PlasmaExtras.Representation {
        id: dialog
        collapseMarginsHint: true
        focus: true
        Layout.minimumWidth: Kirigami.Units.gridUnit * 26
        Layout.minimumHeight: Kirigami.Units.gridUnit * 25
        Layout.maximumWidth: Kirigami.Units.gridUnit * 80
        Layout.maximumHeight: Kirigami.Units.gridUnit * 44
        property int currentTab: 0

        header: PlasmaExtras.PlasmoidHeading {
            rightPadding: -1
            bottomPadding: -bottomInset

            ColumnLayout {
                id: headerLayout
                anchors.fill: parent
                spacing: Kirigami.Units.smallSpacing

                RowLayout {
                    Layout.fillWidth: true
                    spacing: Kirigami.Units.smallSpacing

                    Kirigami.Heading {
                        level: 1
                        text: Plasmoid.title && Plasmoid.title.length ? Plasmoid.title : i18n("MagicPods")
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: Kirigami.Units.smallSpacing * 2
                    }

                    Item { Layout.fillWidth: true }

                    PlasmaComponents.ToolButton {
                        id: burgerButton
                        icon.name: "application-menu"
                        display: PlasmaComponents.AbstractButton.IconOnly
                        flat: true
                        onClicked: burgerMenu.popup(burgerButton)

                        PlasmaComponents.ToolTip {
                            text: Local.Texts.menu
                            visible: parent.hovered
                        }
                    }

                    PlasmaComponents.Menu {
                        id: burgerMenu

                        PlasmaComponents.MenuItem {
                            text: Local.Texts.menu_home
                            onTriggered: Qt.openUrlExternally("https://magicpods.app")
                        }
                        PlasmaComponents.MenuItem {
                            text: Local.Texts.menu_issue
                            onTriggered: Qt.openUrlExternally("https://github.com/steam3d/MagicPodsPlasmoid/issues")
                        }
                        PlasmaComponents.MenuItem {
                            text: Local.Texts.menu_donate
                            onTriggered: Qt.openUrlExternally("https://magicpods.app/donate")
                        }
                    }

                    PlasmaComponents.ToolButton {
                        id: pinButton
                        icon.name: checked ? "window-unpin" : "window-pin"
                        display: PlasmaComponents.AbstractButton.IconOnly
                        flat: true
                        checkable: true
                        checked: !root.hideOnWindowDeactivate
                        onClicked: {
                            root.hideOnWindowDeactivate = !pinButton.checked
                            if (pinButton.checked) {
                                root.expanded = true
                            }
                        }
                        Accessible.name: Local.Texts.pin

                        PlasmaComponents.ToolTip {
                            text: Local.Texts.pin
                            visible: parent.hovered
                        }
                    }
                }

                PC3.TabBar {
                    id: tabsHeader
                    Layout.fillWidth: true
                    currentIndex: dialog.currentTab
                    onCurrentIndexChanged: dialog.currentTab = currentIndex

                    PC3.TabButton { text: Local.Texts.tab_overview }
                    PC3.TabButton { text: Local.Texts.tab_audio }
                    PC3.TabButton { text: Local.Texts.tab_controls }
                    PC3.TabButton { text: Local.Texts.tab_devices }
                }
            }
        }

        contentItem: ColumnLayout {
            id: contentLayout
            spacing: 0
            Layout.fillWidth: true
            Layout.fillHeight: true

            StackLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: dialog.currentTab
                visible: root.backendConnected

                // =============================================================
                // TAB 0: OVERVIEW (Battery, ANC & Quick Daily Controls)
                // =============================================================
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    PlasmaComponents.Label {
                        visible: !root.hasInfo
                        anchors.centerIn: parent
                        width: parent.width - Kirigami.Units.gridUnit * 2
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: Local.Texts.headphones_disconnected
                        wrapMode: Text.WordWrap
                    }

                    PC3.ScrollView {
                        id: overviewScrollView
                        anchors.fill: parent
                        visible: root.hasInfo
                        contentWidth: availableWidth
                        clip: true

                        Item {
                            width: overviewScrollView.availableWidth
                            implicitHeight: overviewColumn.implicitHeight + Kirigami.Units.largeSpacing * 2

                            ColumnLayout {
                                id: overviewColumn
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: Kirigami.Units.largeSpacing
                                spacing: Kirigami.Units.mediumSpacing

                                // Device header
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Kirigami.Heading {
                                        level: 2
                                        text: root.infoData?.name ?? ""
                                        font.bold: true
                                        Layout.fillWidth: true
                                        elide: Text.ElideRight
                                    }

                                    PlasmaComponents.Label {
                                        visible: !!(root.firmwareInfoData?.ver1)
                                        text: Local.Texts.firmware + ": " + (root.firmwareInfoData?.ver1 ?? "")
                                        opacity: 0.65
                                        font.pointSize: Kirigami.Theme.smallFont.pointSize
                                    }
                                }

                                // Battery row
                                Row {
                                    Layout.fillWidth: true
                                    Layout.topMargin: Kirigami.Units.smallSpacing
                                    spacing: Kirigami.Units.largeSpacing * 1.5
                                    visible: root.batteryData !== null

                                    BatteryItem {
                                        title: Local.Texts.battery_left
                                        battery: root.batteryData?.left?.battery ?? 0
                                        isCharging: root.batteryData?.left?.charging ?? false
                                        status: root.batteryData?.left?.status ?? 0
                                    }
                                    BatteryItem {
                                        title: Local.Texts.battery_right
                                        battery: root.batteryData?.right?.battery ?? 0
                                        isCharging: root.batteryData?.right?.charging ?? false
                                        status: root.batteryData?.right?.status ?? 0
                                    }
                                    BatteryItem {
                                        title: Local.Texts.battery_case
                                        battery: root.batteryData?.case?.battery ?? 0
                                        isCharging: root.batteryData?.case?.charging ?? false
                                        status: root.batteryData?.case?.status ?? 0
                                    }
                                    BatteryItem {
                                        title: Local.Texts.battery_single
                                        battery: root.batteryData?.single?.battery ?? 0
                                        isCharging: root.batteryData?.single?.charging ?? false
                                        status: root.batteryData?.single?.status ?? 0
                                    }
                                }

                                // ANC mode buttons
                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.topMargin: Kirigami.Units.smallSpacing
                                    spacing: Kirigami.Units.smallSpacing
                                    visible: root.ancData !== null

                                    PlasmaComponents.Button {
                                        Layout.fillWidth: true
                                        checkable: true
                                        checked: root.selectedAnc === root.ancModes.OFF
                                        visible: ((root.ancData?.options ?? 0) & root.ancModes.OFF) !== 0
                                        enabled: !(root.ancData?.readonly ?? true)
                                        onClicked: if (root.ancData) {
                                            root.selectedAnc = root.ancModes.OFF
                                            root.ancData.selected = root.selectedAnc
                                            backend.setAnc(root.currentAddress(), root.selectedAnc)
                                        }
                                        contentItem: Kirigami.Icon {
                                            anchors.centerIn: parent
                                            source: Qt.resolvedUrl("../icons/Off.svg")
                                            implicitWidth: 22
                                            implicitHeight: 22
                                        }
                                        PlasmaComponents.ToolTip {
                                            text: Local.Texts.anc_off
                                            visible: parent.hovered
                                        }
                                    }

                                    PlasmaComponents.Button {
                                        Layout.fillWidth: true
                                        checkable: true
                                        checked: root.selectedAnc === root.ancModes.TRANSPARENCY
                                        visible: ((root.ancData?.options ?? 0) & root.ancModes.TRANSPARENCY) !== 0
                                        enabled: !(root.ancData?.readonly ?? true)
                                        onClicked: if (root.ancData) {
                                            root.selectedAnc = root.ancModes.TRANSPARENCY
                                            root.ancData.selected = root.selectedAnc
                                            backend.setAnc(root.currentAddress(), root.selectedAnc)
                                        }
                                        contentItem: Kirigami.Icon {
                                            anchors.centerIn: parent
                                            source: Qt.resolvedUrl("../icons/Tra.svg")
                                            implicitWidth: 22
                                            implicitHeight: 22
                                        }
                                        PlasmaComponents.ToolTip {
                                            text: Local.Texts.anc_tra
                                            visible: parent.hovered
                                        }
                                    }

                                    PlasmaComponents.Button {
                                        Layout.fillWidth: true
                                        checkable: true
                                        checked: root.selectedAnc === root.ancModes.ADAPTIVE
                                        visible: ((root.ancData?.options ?? 0) & root.ancModes.ADAPTIVE) !== 0
                                        enabled: !(root.ancData?.readonly ?? true)
                                        onClicked: if (root.ancData) {
                                            root.selectedAnc = root.ancModes.ADAPTIVE
                                            root.ancData.selected = root.selectedAnc
                                            backend.setAnc(root.currentAddress(), root.selectedAnc)
                                        }
                                        contentItem: Kirigami.Icon {
                                            anchors.centerIn: parent
                                            source: Qt.resolvedUrl("../icons/Adaptive.svg")
                                            implicitWidth: 22
                                            implicitHeight: 22
                                        }
                                        PlasmaComponents.ToolTip {
                                            text: Local.Texts.anc_adaptive
                                            visible: parent.hovered
                                        }
                                    }

                                    PlasmaComponents.Button {
                                        Layout.fillWidth: true
                                        checkable: true
                                        checked: root.selectedAnc === root.ancModes.WIND
                                        visible: ((root.ancData?.options ?? 0) & root.ancModes.WIND) !== 0
                                        enabled: !(root.ancData?.readonly ?? true)
                                        onClicked: if (root.ancData) {
                                            root.selectedAnc = root.ancModes.WIND
                                            root.ancData.selected = root.selectedAnc
                                            backend.setAnc(root.currentAddress(), root.selectedAnc)
                                        }
                                        contentItem: Kirigami.Icon {
                                            anchors.centerIn: parent
                                            source: Qt.resolvedUrl("../icons/Wind.svg")
                                            implicitWidth: 22
                                            implicitHeight: 22
                                        }
                                        PlasmaComponents.ToolTip {
                                            text: Local.Texts.anc_wind
                                            visible: parent.hovered
                                        }
                                    }

                                    PlasmaComponents.Button {
                                        Layout.fillWidth: true
                                        checkable: true
                                        checked: root.selectedAnc === root.ancModes.ANC
                                        visible: ((root.ancData?.options ?? 0) & root.ancModes.ANC) !== 0
                                        enabled: !(root.ancData?.readonly ?? true)
                                        onClicked: if (root.ancData) {
                                            root.selectedAnc = root.ancModes.ANC
                                            root.ancData.selected = root.selectedAnc
                                            backend.setAnc(root.currentAddress(), root.selectedAnc)
                                        }
                                        contentItem: Kirigami.Icon {
                                            anchors.centerIn: parent
                                            source: Qt.resolvedUrl("../icons/Noise.svg")
                                            implicitWidth: 22
                                            implicitHeight: 22
                                        }
                                        PlasmaComponents.ToolTip {
                                            text: Local.Texts.anc_anc
                                            visible: parent.hovered
                                        }
                                    }
                                }

                                // Quick Controls section
                                SectionHeader {
                                    visible: root.hasQuickControls
                                    text: Local.Texts.section_quick
                                    showSeparator: true
                                }

                                // Quick: HD Microphone
                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.highResolutionMicrophoneData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.high_resolution_microphone
                                        tooltip: Local.Texts.high_resolution_microphone_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.highResolutionMicrophoneData?.selected ?? false
                                        enabled: !(root.highResolutionMicrophoneData?.readonly ?? true)
                                        onToggled: {
                                            if (root.highResolutionMicrophoneData) {
                                                root.highResolutionMicrophoneData.selected = checked
                                                backend.setCapability("highResolutionMicrophone", root.currentAddress(), checked)
                                            }
                                        }
                                    }
                                }

                                // Quick: Bluetooth codec
                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.bluetoothCodec !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.bluetooth_codec
                                        tooltip: root.bluetoothCodecTooltip
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: (root.bluetoothCodec?.options ?? []).map(function(option) { return option[0] })
                                        currentIndex: {
                                            var options = root.bluetoothCodec?.options || []
                                            for (var i = 0; i < options.length; i++) {
                                                if (options[i][0] === root.bluetoothCodec.selected) return i
                                            }
                                            return -1
                                        }
                                        enabled: !(root.bluetoothCodec?.readonly ?? true)
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                        onActivated: index => {
                                            var options = root.bluetoothCodec?.options || []
                                            if (root.bluetoothCodec && index >= 0 && options[index]) {
                                                var nextValue = options[index][0]
                                                if (root.bluetoothCodec.selected !== nextValue) {
                                                    root.bluetoothCodec.selected = nextValue
                                                    backend.setCapability("bluetoothCodec", root.currentAddress(), nextValue)
                                                }
                                            }
                                        }
                                    }
                                }

                                // Quick: Conversation awareness
                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.conversationAwarenessData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.conversation_awareness
                                        tooltip: Local.Texts.conversation_awareness_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.conversationAwarenessEnabled
                                        enabled: !(root.conversationAwarenessData?.readonly ?? true)
                                        onToggled: root.setConversationAwarenessField("enabled", checked)
                                    }
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // TAB 1: AUDIO (HD Mic, EQ, Noise Control, Smart Audio & Ear)
                // =============================================================
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    PlasmaComponents.Label {
                        visible: !root.hasInfo || !root.hasAudioTabContent
                        anchors.centerIn: parent
                        width: parent.width - Kirigami.Units.gridUnit * 2
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: root.hasInfo ? Local.Texts.no_controls_available : Local.Texts.headphones_disconnected
                        wrapMode: Text.WordWrap
                    }

                    PC3.ScrollView {
                        id: audioScrollView
                        anchors.fill: parent
                        visible: root.hasInfo && root.hasAudioTabContent
                        contentWidth: availableWidth
                        clip: true

                        Item {
                            width: audioScrollView.availableWidth
                            implicitHeight: audioColumn.implicitHeight + Kirigami.Units.largeSpacing * 2

                            ColumnLayout {
                                id: audioColumn
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: Kirigami.Units.largeSpacing
                                spacing: Kirigami.Units.mediumSpacing

                                // --- Section: HD Microphone ---
                                SectionHeader {
                                    visible: root.hasMicSection
                                    text: Local.Texts.section_hd_mic
                                    showSeparator: false
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.highResolutionMicrophoneData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.high_resolution_microphone
                                        tooltip: Local.Texts.high_resolution_microphone_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.highResolutionMicrophoneData?.selected ?? false
                                        enabled: !(root.highResolutionMicrophoneData?.readonly ?? true)
                                        onToggled: {
                                            if (root.highResolutionMicrophoneData) {
                                                root.highResolutionMicrophoneData.selected = checked
                                                backend.setCapability("highResolutionMicrophone", root.currentAddress(), checked)
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.leftMargin: Kirigami.Units.largeSpacing
                                    visible: root.hasMicSection
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.settings_mic_agc
                                        tooltip: Local.Texts.settings_mic_agc_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.settingMicAgc
                                        onToggled: {
                                            root.settingMicAgc = checked
                                            backend.setSetting("magicpods", "aap_mic_agc", checked)
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.leftMargin: Kirigami.Units.largeSpacing
                                    visible: root.hasMicSection
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.settings_mic_a2dp_reset
                                        tooltip: Local.Texts.settings_mic_a2dp_reset_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.settingMicA2dpReset
                                        onToggled: {
                                            root.settingMicA2dpReset = checked
                                            backend.setSetting("magicpods", "aap_mic_a2dp_reset", checked)
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.leftMargin: Kirigami.Units.largeSpacing
                                    visible: root.hasMicSection
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.settings_mic_keep_alive
                                        tooltip: Local.Texts.settings_mic_keep_alive_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.settingMicKeepAlive
                                        onToggled: {
                                            root.settingMicKeepAlive = checked
                                            backend.setSetting("magicpods", "aap_mic_keep_alive", checked)
                                        }
                                    }
                                }

                                // --- Section: Sound & Equalizer ---
                                SectionHeader {
                                    visible: root.hasSoundEqSection
                                    text: Local.Texts.section_sound_eq
                                    showSeparator: root.hasMicSection
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.customEqData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.custom_eq
                                        tooltip: Local.Texts.custom_eq_description
                                    }

                                    PlasmaComponents.Switch {
                                        id: customEqSwitch
                                        checked: root.customEqData?.selected?.enabled ?? false
                                        enabled: !(root.customEqData?.readonly ?? true)
                                        onToggled: root.sendCustomEq("enabled", checked)
                                    }
                                }

                                Repeater {
                                    model: [
                                        { field: "low", label: Local.Texts.custom_eq_low },
                                        { field: "mid", label: Local.Texts.custom_eq_mid },
                                        { field: "high", label: Local.Texts.custom_eq_high }
                                    ]
                                    delegate: RowLayout {
                                        id: eqRow
                                        required property var modelData
                                        Layout.fillWidth: true
                                        Layout.leftMargin: Kirigami.Units.largeSpacing
                                        visible: root.customEqData !== null
                                        spacing: Kirigami.Units.smallSpacing

                                        PlasmaComponents.Label {
                                            text: eqRow.modelData.label
                                            Layout.fillWidth: true
                                            wrapMode: Text.WordWrap
                                            opacity: customEqSwitch.checked ? 1.0 : 0.6
                                        }

                                        PlasmaComponents.Slider {
                                            id: eqSlider
                                            implicitWidth: root.controlWidth - Kirigami.Units.gridUnit * 2.5 - Kirigami.Units.smallSpacing
                                            from: 0
                                            to: 100
                                            stepSize: 1
                                            value: root.customEqValue(eqRow.modelData.field)
                                            enabled: !(root.customEqData?.readonly ?? true) && customEqSwitch.checked
                                            onPressedChanged: {
                                                if (!pressed) {
                                                    root.sendCustomEq(eqRow.modelData.field, root.toInteger(value))
                                                }
                                            }
                                        }

                                        PlasmaComponents.Label {
                                            Layout.minimumWidth: Kirigami.Units.gridUnit * 2.5
                                            horizontalAlignment: Text.AlignRight
                                            opacity: customEqSwitch.checked ? 1.0 : 0.6
                                            text: Math.round(eqSlider.value) + "%"
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.personalizedVolumeData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.personalized_volume
                                        tooltip: Local.Texts.personalized_volume_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.personalizedVolumeData?.selected ?? false
                                        enabled: !(root.personalizedVolumeData?.readonly ?? true)
                                        onToggled: {
                                            if (root.personalizedVolumeData) {
                                                root.personalizedVolumeData.selected = checked
                                                backend.setCapability("personalizedVolume", root.currentAddress(), checked)
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.toneVolumeData !== null
                                    spacing: Kirigami.Units.smallSpacing

                                    InfoLabel {
                                        text: Local.Texts.tone_volume
                                        tooltip: Local.Texts.tone_volume_description
                                    }

                                    PlasmaComponents.Slider {
                                        id: toneVolumeSlider
                                        implicitWidth: root.controlWidth - Kirigami.Units.gridUnit * 2.5 - Kirigami.Units.smallSpacing
                                        from: 15
                                        to: 125
                                        stepSize: 1
                                        value: root.toneVolumeData?.selected ?? 50
                                        enabled: !(root.toneVolumeData?.readonly ?? true)
                                        onPressedChanged: {
                                            if (!pressed && root.toneVolumeData) {
                                                const nextValue = root.toInteger(value)
                                                root.toneVolumeData.selected = nextValue
                                                backend.setCapability("toneVolume", root.currentAddress(), nextValue)
                                            }
                                        }
                                    }

                                    PlasmaComponents.Label {
                                        Layout.minimumWidth: Kirigami.Units.gridUnit * 2.5
                                        horizontalAlignment: Text.AlignRight
                                        text: Math.round(toneVolumeSlider.value) + "%"
                                    }
                                }

                                // --- Section: Noise Control ---
                                SectionHeader {
                                    visible: root.hasNoiseSection
                                    text: Local.Texts.section_noise_control
                                    showSeparator: root.hasMicSection || root.hasSoundEqSection
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.adaptiveAudioNoiseData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.adaptive_audio_noise
                                        tooltip: Local.Texts.adaptive_audio_noise_description
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: [
                                            Local.Texts.adaptive_audio_noise_more,
                                            Local.Texts.adaptive_audio_noise_default,
                                            Local.Texts.adaptive_audio_noise_less
                                        ]
                                        currentIndex: {
                                            const val = root.adaptiveAudioNoiseData?.selected
                                            if (val === 0) return 0
                                            if (val === 50) return 1
                                            if (val === 100) return 2
                                            return 1
                                        }
                                        enabled: !(root.adaptiveAudioNoiseData?.readonly ?? true)
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                        onActivated: index => {
                                            if (root.adaptiveAudioNoiseData) {
                                                const nextVal = index === 0 ? 0 : (index === 1 ? 50 : 100)
                                                root.adaptiveAudioNoiseData.selected = nextVal
                                                backend.setCapability("adaptiveAudioNoise", root.currentAddress(), nextVal)
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.ancOneAirPodData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.anc_one_airpod
                                        tooltip: Local.Texts.anc_one_airpod_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.ancOneAirPodData?.selected ?? false
                                        enabled: !(root.ancOneAirPodData?.readonly ?? true)
                                        onToggled: {
                                            if (root.ancOneAirPodData) {
                                                root.ancOneAirPodData.selected = checked
                                                backend.setCapability("ancOneAirPod", root.currentAddress(), checked)
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.ancOffModeData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.anc_off_mode
                                        tooltip: Local.Texts.anc_off_mode_description
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: [
                                            Local.Texts.anc_off_mode_do_not_change,
                                            Local.Texts.anc_off_mode_enabled,
                                            Local.Texts.anc_off_mode_disabled
                                        ]
                                        currentIndex: {
                                            const value = root.ancOffModeData?.selected
                                            if (value === -1) return 0
                                            if (value === 1) return 1
                                            if (value === 2) return 2
                                            return -1
                                        }
                                        enabled: !(root.ancOffModeData?.readonly ?? true)
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                        onActivated: index => {
                                            if (root.ancOffModeData && index >= 0) {
                                                const nextValue = index === 0 ? -1 : index
                                                root.ancOffModeData.selected = nextValue
                                                backend.setCapability("ancOffMode", root.currentAddress(), nextValue)
                                            }
                                        }
                                    }
                                }

                                // --- Section: Smart Audio & Ear Detection ---
                                SectionHeader {
                                    visible: root.hasSmartAudioSection
                                    text: Local.Texts.section_smart_audio
                                    showSeparator: root.hasMicSection || root.hasSoundEqSection || root.hasNoiseSection
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.conversationAwarenessData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.conversation_awareness
                                        tooltip: Local.Texts.conversation_awareness_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.conversationAwarenessEnabled
                                        enabled: !(root.conversationAwarenessData?.readonly ?? true)
                                        onToggled: root.setConversationAwarenessField("enabled", checked)
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.leftMargin: Kirigami.Units.largeSpacing
                                    visible: root.conversationAwarenessData !== null
                                    spacing: Kirigami.Units.smallSpacing

                                    InfoLabel {
                                        text: Local.Texts.conversation_awareness_lower_volume
                                        tooltip: Local.Texts.conversation_awareness_lower_volume_description
                                    }

                                    PlasmaComponents.Slider {
                                        id: conversationAwarenessVolumeSlider
                                        implicitWidth: root.controlWidth - Kirigami.Units.gridUnit * 2.5 - Kirigami.Units.smallSpacing
                                        from: 0
                                        to: 100
                                        stepSize: 1
                                        value: root.conversationAwarenessData?.selected?.volume ?? 0
                                        enabled: !(root.conversationAwarenessData?.readonly ?? true)
                                        onPressedChanged: {
                                            if (!pressed) {
                                                root.setConversationAwarenessField("volume", root.toInteger(value))
                                            }
                                        }
                                    }

                                    PlasmaComponents.Label {
                                        Layout.minimumWidth: Kirigami.Units.gridUnit * 2.5
                                        horizontalAlignment: Text.AlignRight
                                        text: root.volumeReductionLabel(conversationAwarenessVolumeSlider.value)
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.earDetectionData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.ear_detection_pause_media
                                        tooltip: Local.Texts.ear_detection_pause_media_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.earDetectionData?.selected?.pauseMedia ?? false
                                        enabled: !(root.earDetectionData?.readonly ?? true)
                                        onToggled: root.setEarDetectionField("pauseMedia", checked)
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.earDetectionData !== null
                                    spacing: Kirigami.Units.smallSpacing

                                    InfoLabel {
                                        text: Local.Texts.ear_detection_lower_volume
                                        tooltip: Local.Texts.ear_detection_lower_volume_description
                                    }

                                    PlasmaComponents.Slider {
                                        id: earDetectionVolumeSlider
                                        implicitWidth: root.controlWidth - Kirigami.Units.gridUnit * 2.5 - Kirigami.Units.smallSpacing
                                        from: 0
                                        to: 100
                                        stepSize: 1
                                        value: root.earDetectionData?.selected?.lowerVolume ?? 0
                                        enabled: !(root.earDetectionData?.readonly ?? true)
                                        onPressedChanged: {
                                            if (!pressed) {
                                                root.setEarDetectionField("lowerVolume", root.toInteger(value))
                                            }
                                        }
                                    }

                                    PlasmaComponents.Label {
                                        Layout.minimumWidth: Kirigami.Units.gridUnit * 2.5
                                        horizontalAlignment: Text.AlignRight
                                        text: root.volumeReductionLabel(earDetectionVolumeSlider.value)
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.earDetectionData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.ear_detection_switch_to_speaker
                                        tooltip: Local.Texts.ear_detection_switch_to_speaker_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.earDetectionData?.selected?.switchToSpeakers ?? false
                                        enabled: !(root.earDetectionData?.readonly ?? true)
                                        onToggled: root.setEarDetectionField("switchToSpeakers", checked)
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.sleepDetectionData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.sleep_detection
                                        tooltip: Local.Texts.sleep_detection_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.sleepDetectionData?.selected ?? false
                                        enabled: !(root.sleepDetectionData?.readonly ?? true)
                                        onToggled: {
                                            if (root.sleepDetectionData) {
                                                root.sleepDetectionData.selected = checked
                                                backend.setCapability("sleepDetection", root.currentAddress(), checked)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // TAB 2: CONTROLS (Gestures, Stem/Crown, Calls & Battery Care)
                // =============================================================
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    PlasmaComponents.Label {
                        visible: !root.hasInfo || !root.hasControlsTabContent
                        anchors.centerIn: parent
                        width: parent.width - Kirigami.Units.gridUnit * 2
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: root.hasInfo ? Local.Texts.no_controls_available : Local.Texts.headphones_disconnected
                        wrapMode: Text.WordWrap
                    }

                    PC3.ScrollView {
                        id: controlsScrollView
                        anchors.fill: parent
                        visible: root.hasInfo && root.hasControlsTabContent
                        contentWidth: availableWidth
                        clip: true

                        Item {
                            width: controlsScrollView.availableWidth
                            implicitHeight: controlsColumn.implicitHeight + Kirigami.Units.largeSpacing * 2

                            ColumnLayout {
                                id: controlsColumn
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: Kirigami.Units.largeSpacing
                                spacing: Kirigami.Units.mediumSpacing

                                // --- Section: Press & Hold ---
                                SectionHeader {
                                    visible: root.hasPressHoldSection
                                    text: Local.Texts.section_press_hold
                                    showSeparator: false
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.pressAndHoldAirPodModeData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.press_and_hold_mode_left
                                        tooltip: Local.Texts.press_and_hold_mode_description
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: (root.pressAndHoldAirPodModeData?.options ?? []).map(function(v) {
                                            return root.pressAndHoldModeLabel(v)
                                        })
                                        currentIndex: {
                                            const options = root.pressAndHoldAirPodModeData?.options ?? []
                                            return options.indexOf(root.pressAndHoldAirPodModeData?.selected?.left)
                                        }
                                        enabled: !(root.pressAndHoldAirPodModeData?.readonly ?? true)
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                        onActivated: index => {
                                            const options = root.pressAndHoldAirPodModeData?.options ?? []
                                            if (index >= 0 && index < options.length) {
                                                root.setPressAndHoldMode("left", options[index])
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.pressAndHoldAirPodModeData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.press_and_hold_mode_right
                                        tooltip: Local.Texts.press_and_hold_mode_description
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: (root.pressAndHoldAirPodModeData?.options ?? []).map(function(v) {
                                            return root.pressAndHoldModeLabel(v)
                                        })
                                        currentIndex: {
                                            const options = root.pressAndHoldAirPodModeData?.options ?? []
                                            return options.indexOf(root.pressAndHoldAirPodModeData?.selected?.right)
                                        }
                                        enabled: !(root.pressAndHoldAirPodModeData?.readonly ?? true)
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                        onActivated: index => {
                                            const options = root.pressAndHoldAirPodModeData?.options ?? []
                                            if (index >= 0 && index < options.length) {
                                                root.setPressAndHoldMode("right", options[index])
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.pressAndHoldAirPodModeAncData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.press_and_hold_anc
                                        tooltip: Local.Texts.press_and_hold_anc_description
                                    }

                                    MultiSelect {
                                        Layout.preferredWidth: root.controlWidth
                                        title: Local.Texts.press_and_hold_anc
                                        hint: Local.Texts.press_and_hold_anc_hint
                                        doNotApplyLabel: Local.Texts.press_and_hold_anc_do_not_change
                                        value: root.pressAndHoldAirPodModeAncData?.selected ?? -1
                                        enabled: !(root.pressAndHoldAirPodModeAncData?.readonly ?? true)
                                        options: [
                                            { value: 1, icon: Qt.resolvedUrl("../icons/Off.svg"), label: Local.Texts.anc_off },
                                            { value: 4, icon: Qt.resolvedUrl("../icons/Tra.svg"), label: Local.Texts.anc_tra },
                                            { value: 8, icon: Qt.resolvedUrl("../icons/Adaptive.svg"), label: Local.Texts.anc_adaptive },
                                            { value: 2, icon: Qt.resolvedUrl("../icons/Noise.svg"), label: Local.Texts.anc_anc }
                                        ].filter(function(option) {
                                            return ((root.pressAndHoldAirPodModeAncData?.options ?? 0) & option.value) !== 0
                                        })
                                        onValueCommitted: value => {
                                            if (root.pressAndHoldAirPodModeAncData) {
                                                root.pressAndHoldAirPodModeAncData.selected = value
                                                backend.setCapability("pressAndHoldAirPodModeAnc", root.currentAddress(), value)
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.pressSpeedData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.press_speed
                                        tooltip: Local.Texts.press_speed_description
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: [
                                            Local.Texts.press_speed_default,
                                            Local.Texts.press_speed_slower,
                                            Local.Texts.press_speed_slowest
                                        ]
                                        currentIndex: root.pressSpeedData?.selected ?? 0
                                        enabled: !(root.pressSpeedData?.readonly ?? true)
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                        onActivated: index => {
                                            if (root.pressSpeedData) {
                                                root.pressSpeedData.selected = index
                                                backend.setCapability("pressSpeed", root.currentAddress(), index)
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.pressAndHoldDurationData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.press_and_hold_duration
                                        tooltip: Local.Texts.press_and_hold_duration_description
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: [
                                            Local.Texts.press_and_hold_duration_default,
                                            Local.Texts.press_and_hold_duration_shorter,
                                            Local.Texts.press_and_hold_duration_shortest
                                        ]
                                        currentIndex: root.pressAndHoldDurationData?.selected ?? 0
                                        enabled: !(root.pressAndHoldDurationData?.readonly ?? true)
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                        onActivated: index => {
                                            if (root.pressAndHoldDurationData) {
                                                root.pressAndHoldDurationData.selected = index
                                                backend.setCapability("pressAndHoldDuration", root.currentAddress(), index)
                                            }
                                        }
                                    }
                                }

                                // --- Section: Volume & Calls ---
                                SectionHeader {
                                    visible: root.hasVolumeCallsSection
                                    text: Local.Texts.section_volume_calls
                                    showSeparator: root.hasPressHoldSection
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.volumeSwipeData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.volume_swipe
                                        tooltip: Local.Texts.volume_swipe_description
                                    }

                                    PlasmaComponents.Switch {
                                        id: volumeSwipeSwitch
                                        checked: root.volumeSwipeData?.selected ?? false
                                        enabled: !(root.volumeSwipeData?.readonly ?? true)
                                        onToggled: {
                                            if (root.volumeSwipeData) {
                                                root.volumeSwipeData.selected = checked
                                                backend.setCapability("volumeSwipe", root.currentAddress(), checked)
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.leftMargin: Kirigami.Units.largeSpacing
                                    visible: root.volumeSwipeLengthData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.volume_swipe_length
                                        tooltip: Local.Texts.volume_swipe_length_description
                                        labelOpacity: volumeSwipeSwitch.checked ? 1.0 : 0.6
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: [
                                            Local.Texts.volume_swipe_length_default,
                                            Local.Texts.volume_swipe_length_longer,
                                            Local.Texts.volume_swipe_length_longest
                                        ]
                                        currentIndex: root.volumeSwipeLengthData?.selected ?? 0
                                        enabled: !(root.volumeSwipeLengthData?.readonly ?? true) && volumeSwipeSwitch.checked
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                        onActivated: index => {
                                            if (root.volumeSwipeLengthData) {
                                                root.volumeSwipeLengthData.selected = index
                                                backend.setCapability("volumeSwipeLength", root.currentAddress(), index)
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.digitalCrownData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.digital_crown
                                        tooltip: Local.Texts.digital_crown_description
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: [
                                            Local.Texts.digital_crown_do_not_change,
                                            Local.Texts.digital_crown_back_to_front,
                                            Local.Texts.digital_crown_front_to_back
                                        ]
                                        currentIndex: {
                                            const value = root.digitalCrownData?.selected
                                            if (value === -1) return 0
                                            if (value === 1) return 1
                                            if (value === 2) return 2
                                            return -1
                                        }
                                        enabled: !(root.digitalCrownData?.readonly ?? true)
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                        onActivated: index => {
                                            if (root.digitalCrownData && index >= 0) {
                                                const nextValue = index === 0 ? -1 : index
                                                root.digitalCrownData.selected = nextValue
                                                backend.setCapability("digitalCrown", root.currentAddress(), nextValue)
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.endCallData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.end_call
                                        tooltip: Local.Texts.end_call_description
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: [Local.Texts.end_call_twice, Local.Texts.end_call_once]
                                        currentIndex: (root.endCallData?.selected === 3) ? 1 : 0
                                        enabled: !(root.endCallData?.readonly ?? true)
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                        onActivated: index => {
                                            if (root.endCallData) {
                                                root.endCallData.selected = index === 0 ? 2 : 3
                                                backend.setCapability("endCall", root.currentAddress(), root.endCallData.selected)
                                            }
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.endCallData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    PlasmaComponents.Label {
                                        text: Local.Texts.mute_unmute
                                        Layout.fillWidth: true
                                        wrapMode: Text.WordWrap
                                        opacity: 0.75
                                    }

                                    PlasmaComponents.ComboBox {
                                        implicitWidth: root.controlWidth
                                        model: [Local.Texts.end_call_twice, Local.Texts.end_call_once]
                                        currentIndex: (root.endCallData?.selected === 2) ? 1 : 0
                                        enabled: false
                                        popup.width: Math.max(width, popup.implicitWidth)
                                        popup.x: width - popup.width
                                    }
                                }

                                // --- Section: Battery ---
                                SectionHeader {
                                    visible: root.hasBatteryCareSection
                                    text: Local.Texts.section_battery_care
                                    showSeparator: root.hasPressHoldSection || root.hasVolumeCallsSection
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    visible: root.optimizedChargeData !== null
                                    spacing: Kirigami.Units.mediumSpacing

                                    InfoLabel {
                                        text: Local.Texts.optimized_charge
                                        tooltip: Local.Texts.optimized_charge_description
                                    }

                                    PlasmaComponents.Switch {
                                        checked: root.optimizedChargeData?.selected ?? false
                                        enabled: !(root.optimizedChargeData?.readonly ?? true)
                                        onToggled: {
                                            if (root.optimizedChargeData) {
                                                root.optimizedChargeData.selected = checked
                                                backend.setCapability("optimizedCharge", root.currentAddress(), checked)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // =============================================================
                // TAB 3: DEVICES (Bluetooth, Headphones & Backend Service)
                // =============================================================
                PC3.ScrollView {
                    id: devicesScrollView
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentWidth: availableWidth
                    clip: true

                    Item {
                        width: devicesScrollView.availableWidth
                        implicitHeight: devicesColumn.implicitHeight + Kirigami.Units.largeSpacing * 2

                        ColumnLayout {
                            id: devicesColumn
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: Kirigami.Units.largeSpacing
                            spacing: Kirigami.Units.mediumSpacing

                            RowLayout {
                                Layout.fillWidth: true
                                visible: root.hasBtAdapter
                                spacing: Kirigami.Units.mediumSpacing

                                PlasmaComponents.Label {
                                    text: Local.Texts.bluetooth
                                    font.bold: true
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                }

                                PlasmaComponents.Switch {
                                    id: btSwitch
                                    checked: root.btAdapterData?.enabled ?? false
                                    onToggled: {
                                        root.btAdapterData.enabled = checked
                                        if (checked) backend.enableDefaultBluetoothAdapter()
                                        else backend.disableDefaultBluetoothAdapter()
                                    }
                                }
                            }

                            SectionHeader {
                                text: Local.Texts.section_headphones
                                showSeparator: root.hasBtAdapter
                            }

                            PlasmaComponents.Label {
                                text: Local.Texts.headphones_empty
                                Layout.fillWidth: true
                                wrapMode: Text.WordWrap
                                opacity: 0.75
                                visible: !root.hasHeadphones
                            }

                            Repeater {
                                model: root.sortedHeadphones
                                delegate: RowLayout {
                                    id: deviceRow
                                    required property var modelData
                                    Layout.fillWidth: true
                                    spacing: Kirigami.Units.mediumSpacing
                                    enabled: !root.hasBtAdapter || btSwitch.checked

                                    PlasmaComponents.Label {
                                        text: deviceRow.modelData.name
                                        Layout.fillWidth: true
                                        wrapMode: Text.WordWrap
                                    }

                                    PlasmaComponents.Switch {
                                        checked: deviceRow.modelData.connected
                                        onToggled: {
                                            deviceRow.modelData.connected = checked
                                            if (deviceRow.modelData.address) {
                                                if (checked) backend.connectDevice(deviceRow.modelData.address)
                                                else backend.disconnectDevice(deviceRow.modelData.address)
                                            }
                                        }
                                    }
                                }
                            }

                            SectionHeader {
                                text: Local.Texts.section_service
                                showSeparator: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Kirigami.Units.mediumSpacing

                                InfoLabel {
                                    text: Local.Texts.settings_log_level
                                    tooltip: Local.Texts.settings_log_level_description
                                }

                                PlasmaComponents.ComboBox {
                                    implicitWidth: root.controlWidth
                                    readonly property var levels: [0, 10, 20, 30, 40, 50]
                                    model: ["Trace", "Debug", "Info", "Warn", "Error", "Critical"]
                                    currentIndex: Math.max(0, levels.indexOf(root.settingLogLevel))
                                    popup.width: Math.max(width, popup.implicitWidth)
                                    popup.x: width - popup.width
                                    onActivated: index => {
                                        const level = levels[index]
                                        if (level !== undefined) {
                                            root.settingLogLevel = level
                                            backend.setLogLevel(level)
                                        }
                                    }
                                }
                            }

                            PlasmaComponents.Label {
                                visible: backend.backendVersion.length > 0
                                opacity: 0.65
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                text: Local.Texts.settings_backend + ": MagicPodsCore " + backend.backendVersion + (backend.backendApi >= 0 ? " (API " + backend.backendApi + ")" : "")
                            }
                        }
                    }
                }
            }

            // Disconnected backend state
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: !root.backendConnected

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: Kirigami.Units.mediumSpacing
                    width: Math.min(parent.width, Kirigami.Units.gridUnit * 30)

                    Kirigami.Heading {
                        level: 1
                        text: Local.Texts.socket_error_header
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        font.bold: true
                        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.4
                    }
                    PlasmaComponents.Label {
                        text: Local.Texts.socket_error_description
                        wrapMode: Text.WordWrap
                        horizontalAlignment: Text.AlignHCenter
                        Layout.fillWidth: true
                    }

                    PlasmaComponents.Button {
                        text: Local.Texts.socket_error_button
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: Kirigami.Units.largeSpacing
                        onClicked: backend.connectSocket()
                    }
                }
            }
        }
    }
}
