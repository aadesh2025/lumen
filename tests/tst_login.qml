// MOCK tests: the real login screen (Main.qml) with stand-in SDDM objects.
// They prove how the screen behaves, NOT that real authentication works.
import QtQuick
import QtTest

Item {
    id: host
    width: 640
    height: 360

    // Stand-ins for what SDDM provides. Main.qml finds them by name.
    QtObject {
        id: sddm
        property bool canReboot: true
        property bool canPowerOff: true
        property var calls: []
        property int reboots: 0
        property int shutdowns: 0
        signal loginFailed
        signal loginSucceeded
        signal informationMessage(string message)
        function login(user, secret, session) { calls = calls.concat([{ user: user, secret: secret, session: session }]); }
        function reboot() { reboots++; }
        function powerOff() { shutdowns++; }
    }
    QtObject {
        id: config
        function stringValue(key) { return "star"; }
    }
    QtObject {
        id: keyboard
        property bool capsLock: false
    }
    ListModel {
        id: userModel
        property int lastIndex: 0
        property string lastUser: "alex"
    }
    ListModel {
        id: sessionModel
        property int lastIndex: 0
    }

    Component {
        id: screen
        Loader { anchors.fill: parent; source: "../sddm/lumen/Main.qml" }
    }

    TestCase {
        name: "Login"
        when: windowShown

        property var page
        property var input
        property var scene

        function init() {
            userModel.clear();
            userModel.append({ name: "alex", realName: "Alex Example" });
            userModel.append({ name: "sam", realName: "" });
            userModel.lastIndex = 0;
            userModel.lastUser = "alex";
            sessionModel.clear();
            sessionModel.append({ name: "Plasma" });
            sessionModel.append({ name: "Hyprland" });
            sessionModel.lastIndex = 0;
            sddm.calls = [];
            sddm.reboots = sddm.shutdowns = 0;
            sddm.canReboot = sddm.canPowerOff = true;
            keyboard.capsLock = false;
            load();
        }
        function load() {
            const loader = createTemporaryObject(screen, host);
            verify(loader.item, "Main.qml loaded");
            page = loader.item;
            input = findChild(page, "input");
            verify(input, "password field found");
            scene = input.parent;
            input.forceActiveFocus();
            tryCompare(input, "activeFocus", true);
        }
        function type(text) {
            for (const c of text)
                keyClick(c);
        }
        function enter() { keyClick(Qt.Key_Return); }
        function findText(item, text) {
            if (item !== input && item.text === text && item.visible)
                return item;
            for (const child of item.children) {
                const found = findText(child, text);
                if (found)
                    return found;
            }
            return null;
        }
        function clickText(text) {
            const item = findText(page, text);
            verify(item, "control shown: " + text);
            waitForRendering(page);  // the row must be laid out before clicking
            wait(50);
            mouseClick(item);
        }

        function test_correct_password() {
            type("secret1");
            enter();
            compare(sddm.calls.length, 1);
            compare(sddm.calls[0].user, "alex");
            compare(sddm.calls[0].secret, "secret1");
            compare(sddm.calls[0].session, 0);
            compare(scene.busy, true);
            sddm.loginSucceeded();
            compare(scene.leaving, true);
            compare(input.readOnly, true);
        }
        function test_wrong_password_then_retry() {
            for (let attempt = 1; attempt <= 5; attempt++) {
                type("nope");
                enter();
                compare(sddm.calls.length, attempt);
                sddm.loginFailed();
                compare(input.text, "");
                compare(scene.message, "Wrong password");
                compare(scene.busy, false);
                compare(input.activeFocus, true);
            }
        }
        function test_no_second_submit_while_checking() {
            type("abc");
            enter();
            enter();
            type("more");
            compare(sddm.calls.length, 1);
            compare(input.text, "abc");
        }
        function test_masked() {
            type("abc");
            compare(input.echoMode, TextInput.Password);
            compare(input.passwordMaskDelay, 0);
            compare(input.opacity, 0);
            verify(!findText(page, "abc"), "typed text is never drawn");
        }
        function test_special_characters() {
            const secret = "a B\"'\\$`;&|<>!@#%^*()";
            type(secret);
            enter();
            compare(sddm.calls[0].secret, secret);
        }
        function test_non_ascii_and_long_passwords_are_passed_through() {
            // Sets the field directly: this does not test a keyboard layout.
            const secret = "pässwörd€ñ中" + "x".repeat(500);
            input.text = secret;
            input.accepted();
            compare(sddm.calls[0].secret, secret);
        }
        function test_escape_clears() {
            type("abc");
            keyClick(Qt.Key_Escape);
            compare(input.text, "");
            compare(scene.letters, 0);
        }
        function test_caps_lock_warning() {
            keyboard.capsLock = true;
            verify(findText(page, "Caps Lock is on"));
        }
        function test_switch_user() {
            type("ab");
            clickText("alex");
            compare(page.account, "sam");
            compare(page.displayName, "Sam");
            compare(input.text, "");
            input.forceActiveFocus();
            type("x1");
            enter();
            compare(sddm.calls[0].user, "sam");
        }
        function test_switch_session() {
            clickText("Plasma");
            input.forceActiveFocus();
            type("x1");
            enter();
            compare(sddm.calls[0].session, 1);
        }
        function test_single_session_is_hidden() {
            sessionModel.remove(1);
            verify(!findText(page, "Plasma"));
        }
        function test_long_names() {
            userModel.clear();
            userModel.append({ name: "a".repeat(200), realName: "B".repeat(200) });
            load();
            type("x1");
            enter();
            compare(sddm.calls[0].user, "a".repeat(200));
        }
        function test_no_remembered_user_uses_the_listed_account() {
            // A fresh SDDM has no last user. The screen once sent the name "user" here.
            userModel.lastUser = "";
            load();
            compare(page.account, "alex");
            type("x1");
            enter();
            compare(sddm.calls[0].user, "alex");
        }
        function test_session_name_is_shown() {
            verify(findText(page, "Plasma"));
        }
        function test_missing_user_data() {
            userModel.clear();
            load();
            compare(page.account, "alex");  // falls back to the last user
        }
        function test_missing_session_data() {
            sessionModel.clear();
            load();
            type("x1");
            enter();
            compare(sddm.calls[0].session, 0);
        }
        function test_power_buttons() {
            clickText("Restart");
            clickText("Shut down");
            compare(sddm.reboots, 1);
            compare(sddm.shutdowns, 1);
            sddm.canReboot = sddm.canPowerOff = false;
            verify(!findText(page, "Restart"));
            verify(!findText(page, "Shut down"));
        }

        // Known defects from docs/PHASE_2A_GAP_REPORT.md, not fixed yet.
        function test_D2_account_without_password() {
            enter();
            enter();
            expectFail("", "D2: an empty password is never submitted");
            compare(sddm.calls.length, 1);
        }
        function test_D3_information_message() {
            type("abc");
            sddm.informationMessage("Your password expires in 3 days");
            expectFail("", "D3: a notice clears the field like a failed login");
            compare(input.text, "abc");
        }
    }
}
