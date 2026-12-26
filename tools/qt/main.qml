// Lumen picker app: browse and preview all 39 login designs, set or test them.
// Plain Qt Quick 6 (no Quickshell) so it works on any supported Linux distro.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: root
    title: "Lumen — login designs"
    width: 1180
    height: 680
    minimumWidth: 900
    minimumHeight: 540
    visible: true
    color: "#101218"

    property var catalogItems: []
    readonly property var themes: catalogItems
    Loader {
        source: lumenRoot + "Catalog.qml"
        onLoaded: catalogItems = item.themes
    }
    readonly property var groups: ["All", "Cinematic", "Space", "Bright", "Anime videos", "Drawn", "Scenes"]
    property string group: "All"
    property string search: ""
    property string current: lumen.current
    property int index: 0
    property string status: ""
    readonly property var shown: themes.map((t, i) => i).filter(i =>
        (group === "All" || kind(themes[i]) === group) &&
        (search === "" || themes[i].name.toLowerCase().includes(search.toLowerCase()) || themes[i].id.includes(search.toLowerCase())))
    readonly property var selected: themes[index] || themes[0]

    function kind(t) {
        return t.id.startsWith("real") ? "Cinematic"
             : (t.id.startsWith("space") || t.id === "horizon") ? "Space"
             : t.id.startsWith("bright") ? "Bright"
             : t.id.startsWith("live") ? "Anime videos"
             : t.fan ? "Drawn" : "Scenes";
    }
    function look(i) {
        index = i;
        status = "";
        cards.positionViewAtIndex(Math.max(0, shown.indexOf(i)), ListView.Contain);
    }
    function step(d) {
        const n = shown.length;
        if (n === 0) return;
        const at = shown.indexOf(index);
        look(shown[at < 0 ? 0 : (at + d + n) % n]);
    }
    function apply() {
        if (!selected) return;
        status = lumen.setTheme(selected.id) ? "Now in use: " + selected.name : "Could not save design";
        current = lumen.current;
    }
    function test() {
        if (selected) lumen.testTheme(selected.id);
    }

    Component.onCompleted: {
        const start = themes.findIndex(t => t.id === current);
        if (start >= 0) look(start);
    }
    Connections {
        target: lumen
        function onCurrentChanged() { current = lumen.current }
    }
    Shortcut { sequences: ["Left"]; onActivated: step(-1) }
    Shortcut { sequences: ["Right"]; onActivated: step(1) }
    Shortcut { sequences: ["Return"]; onActivated: apply() }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // Sidebar: groups + search
        Rectangle {
            Layout.preferredWidth: 210
            Layout.fillHeight: true
            color: "#151821"
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10
                Text {
                    text: "Lumen"
                    color: "#f2f4f8"
                    font { pixelSize: 24; bold: true }
                }
                Text {
                    text: "Login designs"
                    color: "#8d95a8"
                    font.pixelSize: 12
                }
                TextField {
                    id: searchBox
                    Layout.fillWidth: true
                    placeholderText: "Search designs"
                    color: "#f2f4f8"
                    placeholderTextColor: "#666e80"
                    background: Rectangle { radius: 8; color: "#202534" }
                    onTextChanged: root.search = text
                }
                Repeater {
                    model: root.groups
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 36
                        radius: 8
                        color: root.group === modelData ? "#33425e" : (mouse.hovered ? "#232838" : "transparent")
                        Text {
                            anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                            text: modelData
                            color: root.group === modelData ? "#ffffff" : "#aab3c5"
                            font.pixelSize: 14
                        }
                        HoverHandler { id: mouse; cursorShape: Qt.PointingHandCursor }
                        TapHandler { onTapped: root.group = modelData }
                    }
                }
                Item { Layout.fillHeight: true }
                Text {
                    text: root.themes.length + " designs\n" + (root.current || "?") + " in use"
                    color: "#7a8397"
                    font.pixelSize: 12
                    lineHeight: 1.5
                }
            }
        }

        // Design list
        Rectangle {
            Layout.preferredWidth: 330
            Layout.fillHeight: true
            color: "#12151d"
            ListView {
                id: cards
                anchors.fill: parent
                anchors.margins: 10
                model: root.shown
                clip: true
                spacing: 8
                delegate: Rectangle {
                    id: card
                    required property int modelData
                    readonly property var t: root.themes[card.modelData]
                    width: ListView.view.width
                    height: 66
                    radius: 10
                    color: root.index === card.modelData ? "#28344b" : (hover.hovered ? "#1d2230" : "#171b25")
                    border.width: root.index === card.modelData ? 1 : 0
                    border.color: "#6b86b8"
                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 10
                        Rectangle {
                            Layout.preferredWidth: 46
                            Layout.preferredHeight: 46
                            radius: 8
                            color: card.t.page || "#222833"
                            Rectangle {
                                anchors.centerIn: parent
                                width: 16; height: 16; radius: 8
                                color: card.t.ink || "#ffffff"
                            }
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2
                            Text {
                                text: card.t.name
                                color: "#eef1f7"
                                font { pixelSize: 14; bold: true }
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: card.t.id + (card.t.id === root.current ? "  • in use" : "")
                                color: card.t.id === root.current ? "#9fe0b6" : "#8892a6"
                                font.pixelSize: 11
                            }
                        }
                    }
                    HoverHandler { id: hover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: root.look(card.modelData) }
                }
            }
        }

        // Live preview and actions
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: "#0d0f15"
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 14
                RowLayout {
                    Text {
                        text: root.selected ? root.selected.name : "No matching design"
                        color: "#f2f4f8"
                        font { pixelSize: 20; bold: true }
                        Layout.fillWidth: true
                    }
                    Text {
                        text: root.selected ? (root.selected.type + " • " + root.selected.id) : ""
                        color: "#8892a6"
                        font.pixelSize: 12
                    }
                }
                Rectangle {
                    id: stage
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 12
                    clip: true
                    color: "#000000"
                    Preview {
                        id: preview
                        anchors.fill: parent
                        theme: root.selected
                        displayName: "User"
                    }
                }
                Text {
                    text: root.selected ? (root.selected.about || "") : ""
                    color: "#aab3c5"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
                RowLayout {
                    spacing: 12
                    Button {
                        text: "Use this design"
                        enabled: !!root.selected && root.selected.id !== root.current
                        onClicked: root.apply()
                    }
                    Button {
                        text: "Test in a window"
                        enabled: !!root.selected
                        onClicked: root.test()
                    }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: root.status
                        color: "#9fe0b6"
                        font.pixelSize: 13
                    }
                }
            }
        }
    }
}
