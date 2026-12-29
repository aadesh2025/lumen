// Lumen SDDM Qt 6 login theme.
// Uses the real SDDM context properties: sddm, config, userModel, sessionModel, keyboard.
// All 39 designs share one password interaction: keys light up the scene, wrong password
// plays the design's refuse animation, right password plays its launch animation.
import QtQuick

Item {
    id: root

    property string rootDir: "themes/"
    property var catalog: lumenCatalog.themes
    property string themeId: config.stringValue("current") || "star"
    property var theme: catalog.find(t => t.id === themeId) || catalog[0]
    property int userIndex: Math.max(0, Math.min(userModel.count - 1, userModel.lastIndex))
    property int sessionIndex: Math.max(0, Math.min(sessionModel.count - 1, sessionModel.lastIndex))
    property string account: userAt(userIndex) || userModel.lastUser || "user"
    property string displayName: {
        const r = realAt(userIndex);
        if (r && r !== account)
            return r.split(" ")[0];
        return account.charAt(0).toUpperCase() + account.slice(1);
    }
    property bool awake: false
    property bool capsLock: keyboard ? keyboard.capsLock : false

    // itemAt() does not tell bindings when the list fills up, so count the changes ourselves.
    property int listed: 0
    function userAt(i) {
        listed;
        const d = users.itemAt(i);
        return d ? d.account : "";
    }
    function realAt(i) {
        listed;
        const d = users.itemAt(i);
        return d ? d.real : "";
    }
    function sessionAt(i) {
        listed;
        const d = sessions.itemAt(i);
        return d ? d.name : "";
    }
    function tryLogin() {
        if (scene.busy || scene.leaving || input.text === "")
            return;
        scene.message = "";
        scene.busy = true;
        sddm.login(account, input.text, sessionIndex);
    }
    function fail(msg) {
        input.text = "";
        scene.busy = false;
        scene.message = msg;
        scene.refuse();
        input.forceActiveFocus();
    }

    // Collect the SDDM user names without a visible list.
    Repeater {
        id: users
        model: userModel
        onItemAdded: root.listed++
        onItemRemoved: root.listed++
        delegate: Item {
            property string account: model.name
            property string real: model.realName
            visible: false
        }
    }
    Repeater {
        id: sessions
        model: sessionModel
        onItemAdded: root.listed++
        onItemRemoved: root.listed++
        delegate: Item {
            property string name: model.name
            visible: false
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.fail(scene.message || "Wrong password");
        }
        function onLoginSucceeded() {
            scene.message = "";
            scene.busy = false;
            scene.leaving = true;
        }
        function onInformationMessage(msg) {
            if (msg)
                root.fail(msg);
        }
    }

    Scene {
        id: scene
        anchors.fill: parent
        rootDir: root.rootDir
        theme: root.theme
        displayName: root.displayName
        capsLock: root.capsLock

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onPositionChanged: e => {
                scene.targetX = e.x / width;
                scene.targetY = e.y / height;
                if (["koi", "brightsea"].includes(scene.theme.id) && Math.hypot(e.x - lastX, e.y - lastY) > 0.09 * height) {
                    scene.pulse(e.x / width, e.y / height, 0.4);
                    lastX = e.x;
                    lastY = e.y;
                }
            }
            property real lastX: 0
            property real lastY: 0
            onClicked: e => {
                scene.pulse(e.x / width, e.y / height, 0.8);
                scene.awake = true;
                input.forceActiveFocus();
                idleTimer.restart();
            }
        }

        // Invisible real password entry: characters animate the scene, nothing is shown.
        TextInput {
            id: input
            objectName: "input"
            width: 1
            height: 1
            opacity: 0
            focus: true
            echoMode: TextInput.Password
            passwordMaskDelay: 0
            readOnly: scene.busy || scene.leaving
            onTextEdited: {
                scene.awake = true;
                root.awake = true;
                scene.message = "";
                scene.letters = text.length;
                idleTimer.restart();
            }
            onAccepted: root.tryLogin()
            Keys.onPressed: e => {
                if (e.key === Qt.Key_Escape && !scene.busy && !scene.leaving) {
                    input.text = "";
                    scene.reset();
                    e.accepted = true;
                } else if (!scene.awake) {
                    scene.awake = true;
                    root.awake = true;
                    idleTimer.restart();
                    e.accepted = [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter, Qt.Key_Backspace, Qt.Key_Tab].includes(e.key);
                }
            }
        }
        Timer {
            id: idleTimer
            interval: 45000
            onTriggered: {
                if (scene.busy || scene.leaving)
                    return;
                input.text = "";
                scene.reset();
            }
        }

        // Small controls for multi-user / multi-session systems and power actions.
        Row {
            anchors { right: parent.right; bottom: parent.bottom; margins: 24 * scene.u }
            spacing: 20 * scene.u
            opacity: scene.out * (scene.awake ? 0.85 : 0.45)

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.account
                color: scene.theme.buttons ?? scene.theme.ink
                font { pixelSize: 14 * scene.u }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (userModel.count > 1) {
                            root.userIndex = (root.userIndex + 1) % userModel.count;
                            input.text = "";
                            scene.reset();
                        }
                    }
                }
            }
            Text {
                visible: sessionModel.count > 1
                anchors.verticalCenter: parent.verticalCenter
                text: root.sessionAt(root.sessionIndex)
                color: scene.theme.buttons ?? scene.theme.ink
                font { pixelSize: 14 * scene.u }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.sessionIndex = (root.sessionIndex + 1) % sessionModel.count
                }
            }
            Text {
                visible: sddm.canReboot
                anchors.verticalCenter: parent.verticalCenter
                text: "Restart"
                color: scene.theme.buttons ?? scene.theme.ink
                font { pixelSize: 14 * scene.u }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.reboot()
                }
            }
            Text {
                visible: sddm.canPowerOff
                anchors.verticalCenter: parent.verticalCenter
                text: "Shut down"
                color: scene.theme.buttons ?? scene.theme.ink
                font { pixelSize: 14 * scene.u }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sddm.powerOff()
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: scene.leaving ? 1 : 0
        Behavior on opacity {
            SequentialAnimation {
                PauseAnimation { duration: scene.theme.tail * 1000 }
                NumberAnimation { duration: 260 }
            }
        }
    }

    Catalog { id: lumenCatalog }

    Component.onCompleted: input.forceActiveFocus()
}
