// MOCK render test: every design through idle, typing, wrong password and success.
import QtQuick
import QtTest
import "../sddm/lumen"

Item {
    id: host
    width: 480
    height: 270

    QtObject {
        id: sddm
        property bool canReboot: true
        property bool canPowerOff: true
        signal loginFailed
        signal loginSucceeded
        signal informationMessage(string message)
        function login(user, secret, session) {}
    }
    QtObject { id: config; function stringValue(key) { return "star"; } }
    QtObject { id: keyboard; property bool capsLock: false }
    ListModel { id: userModel; property int lastIndex: 0; property string lastUser: "alex" }
    ListModel { id: sessionModel; property int lastIndex: 0 }
    Catalog { id: catalog }
    Loader { id: loader; anchors.fill: parent; source: "../sddm/lumen/Main.qml" }

    TestCase {
        name: "Designs"
        when: windowShown

        function colours() {
            const image = grabImage(host), seen = {};
            for (let y = 0; y < image.height; y += 4)
                for (let x = 0; x < image.width; x += 4)
                    seen[image.pixel(x, y).toString()] = true;
            return Object.keys(seen).length;
        }
        function test_design_data() {
            return catalog.themes.map(t => ({ tag: t.id, video: !!t.video }));
        }
        function test_design(row) {
            const page = loader.item;
            const input = findChild(page, "input"), scene = input.parent;
            page.themeId = row.tag;
            compare(scene.theme.id, row.tag);
            wait(row.video ? 600 : 250);
            verify(colours() > 10, "idle picture is not blank");
            input.forceActiveFocus();
            keyClick("a");
            keyClick("b");
            compare(scene.letters, 2);
            wait(250);
            verify(colours() > 10, "typing picture is not blank");
            keyClick(Qt.Key_Return);
            sddm.loginFailed();
            compare(scene.message, "Wrong password");
            wait(300);
            verify(colours() > 10, "wrong-password picture is not blank");
            keyClick("c");
            keyClick(Qt.Key_Return);
            sddm.loginSucceeded();
            compare(scene.leaving, true);
            wait(200);
            scene.reset();
            input.text = "";
        }
    }
}
