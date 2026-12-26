// Wraps the shared Scene.qml from the installed theme directory.
import QtQuick

Item {
    id: wrap
    property var theme
    property string rootDir: lumenRoot
    property string displayName: "User"

    Loader {
        anchors.fill: parent
        active: !!wrap.theme && !!wrap.theme.shader
        source: active ? wrap.rootDir + "Scene.qml" : ""
        onLoaded: {
            item.theme = Qt.binding(() => wrap.theme);
            item.rootDir = Qt.binding(() => wrap.rootDir + "themes/");
            item.displayName = Qt.binding(() => wrap.displayName);
            item.awake = true;
        }
    }
}
