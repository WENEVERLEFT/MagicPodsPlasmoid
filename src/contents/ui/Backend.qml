import QtQuick
import QtWebSockets

Item {
    id: backend

    property bool allowReconnect: true
    property int maxAttempts: 5
    property int reconnectAttempts: 0
    property bool active: false
    property int socketState: WebSocket.Closing
    property string backendVersion: ""
    property int backendApi: -1
    width: 0
    height: 0

    signal dataReceived(var json)

    Component.onCompleted: {
        if (active) {
            reconnectAttempts = maxAttempts
            socket.active = true
        }
    }

    function connectSocket() {
        reconnectAttempts = maxAttempts
        allowReconnect = true
        socket.active = false
        socket.active = true
    }

    function disconnectSocket() {
        allowReconnect = false
        socket.active = false
    }

    function sendToSocket(str) {
        if (socket.status === WebSocket.Open) {
            socket.sendTextMessage(str)
        }
    }

    function getAll() {
        sendToSocket(JSON.stringify({ method: "GetAll" }))
    }

    function getInfo() {
        sendToSocket(JSON.stringify({ method: "GetActiveDeviceInfo" }))
    }

    function getDevices() {
        sendToSocket(JSON.stringify({ method: "GetDevices" }))
    }

    function getDefaultBluetoothAdapter() {
        sendToSocket(JSON.stringify({ method: "GetDefaultBluetoothAdapter" }))
    }

    function getSetting(containerName, settingName) {
        sendToSocket(JSON.stringify({
            method: "GetSetting",
            arguments: {
                container: containerName,
                setting: settingName
            }
        }))
    }

    function setSetting(containerName, settingName, newValue) {
        sendToSocket(JSON.stringify({
            method: "SetSetting",
            arguments: {
                container: containerName,
                setting: settingName,
                value: newValue
            }
        }))
    }

    function connectDevice(address) {
        sendToSocket(JSON.stringify({
            method: "ConnectDevice",
            arguments: { address: address }
        }))
    }

    function disconnectDevice(address) {
        sendToSocket(JSON.stringify({
            method: "DisconnectDevice",
            arguments: { address: address }
        }))
    }

    function enableDefaultBluetoothAdapter() {
        sendToSocket(JSON.stringify({ method: "EnableDefaultBluetoothAdapter" }))
    }

    function disableDefaultBluetoothAdapter() {
        sendToSocket(JSON.stringify({ method: "DisableDefaultBluetoothAdapter" }))
    }

    function setAnc(address, value) {
        sendToSocket(JSON.stringify({
            method: "SetCapabilities",
            arguments: {
                address: address,
                capabilities: {
                    anc: { selected: value }
                }
            }
        }))
    }

    function setCapability(capability, address, value) {
        var args = {}
        args[capability] = { selected: value }
        sendToSocket(JSON.stringify({
            method: "SetCapabilities",
            arguments: {
                address: address,
                capabilities: args
            }
        }))
    }

    function setLogLevel(value) {
        setSetting("magicpods", "logLevel", value)
    }

    function requestGlobalSettings() {
        getSetting("magicpods", "aap_mic_agc")
        getSetting("magicpods", "aap_mic_a2dp_reset")
        getSetting("magicpods", "aap_mic_keep_alive")
        getSetting("magicpods", "logLevel")
    }

    WebSocket {
        id: socket
        url: "ws://127.0.0.1:2020"
        active: backend.active
        onStatusChanged: status => {
            backend.socketState = status
            if (status === WebSocket.Open) {
                backend.reconnectAttempts = backend.maxAttempts
                reconnectTimer.stop()
                backend.getAll()
                backend.requestGlobalSettings()
            } else if (status === WebSocket.Closed || status === WebSocket.Error) {
                if (backend.allowReconnect && backend.reconnectAttempts > 0) {
                    backend.reconnectAttempts -= 1
                    reconnectTimer.restart()
                }
            }
        }

        onTextMessageReceived: message => {
            try {
                const parsed = JSON.parse(message)
                if (parsed?.init) {
                    backend.backendVersion = parsed.init.version ?? ""
                    backend.backendApi = parsed.init.api ?? -1
                }
                backend.dataReceived(parsed)
            } catch (e) {
                console.log("Backend parse error", e)
            }
        }
    }

    Timer {
        id: reconnectTimer
        interval: 1500
        repeat: false
        onTriggered: {
            if (backend.allowReconnect) {
                socket.active = false
                socket.active = true
            }
        }
    }
}
