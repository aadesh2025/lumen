// One login design, drawn live: background, clock and greeting. Used by the login page and by the Login Themes app.
import QtQuick
import QtQuick.Window

Item {
    id: scene

    property var theme: ({
        id: "star", ink: "#eceae4", soft: "#b0ceb1", bad: "#f08a7a",
        idle: [0.5, 0.5, 80], awake: [0.5, 0.5, 80], greet: [0.5, 0.5],
        align: "center", weight: 300, shader: "built/star.qsb",
        tail: 2, spots: "sky", buttons: "#eceae4"
    })
    property string rootDir: "themes/"
    property string displayName: "User"
    property date clockDate: new Date()
    property bool awake: false
    property bool busy: false
    property bool leaving: false
    property bool capsLock: false
    property string message: ""
    property int letters: 0
    property real detail: Screen.devicePixelRatio   // draw at the screen's full resolution
    property real ease: 1        // lowered only if the graphics chip cannot keep up
    readonly property real sharpness: 0.67   // effects are drawn at about 720p on a 1080p screen, then scaled up
    property int frames: 0
    property real spent: 0
    readonly property real u: height / 720
    readonly property real wake: wakeValue * wakeValue * (3 - 2 * wakeValue)
    property real wakeValue: 0
    property real targetX: 0.58
    property real targetY: 0.64
    property int slot: 0
    readonly property var swordShape: [[0, -1], [0, -0.56], [-0.36, -0.5], [0.36, -0.5], [-0.085, -0.44], [0.085, -0.44], [-0.085, 0.08], [0.085, 0.08], [-0.075, 0.6], [0.075, 0.6], [0, 1]]

    clip: true

    function pulse(x, y, strength) {
        fx["p" + slot] = Qt.vector4d(x, y, fx.time, strength);
        slot = (slot + 1) % 8;
    }

    // where the wave of letter number i starts
    function spot(i) {
        const a = width / Math.max(1, height);
        if (theme.focus)
            return theme.focus;
        if (theme.spots === "ring") {
            const g = i % 12 / 12 * 2 * Math.PI - Math.PI / 2;
            return [0.5 + 0.366 * Math.cos(g) / a, 0.545 + 0.305 * Math.sin(g)];
        }
        if (theme.spots === "scatter")
            return [0.12 + 0.76 * ((i * 0.618 + 0.13) % 1), 0.14 + 0.7 * ((i * 0.381 + 0.3) % 1)];
        if (theme.spots === "sky")
            return [0.12 + 0.76 * ((i * 0.618 + 0.13) % 1), 0.08 + 0.4 * ((i * 0.381 + 0.3) % 1)];
        if (theme.spots === "line")
            for (let s = 0; s < 11; s++)
                if ((s * 4 + 5) % 11 === i % 11)
                    return [(s + 2.5) / 15, 0.7];
        if (theme.spots === "sword")
            return [0.5 + swordShape[i % 11][0] * 0.225 / a, 0.4 - swordShape[i % 11][1] * 0.225];
        return [0.5, 0.5];
    }

    function letter() {
        const s = spot(letters);
        pulse(s[0], s[1], 1);
        letters++;
    }

    function refuse() {
        letters = 0;
        fx.failAt = fx.time;
        for (let i = 0; i < 3; i++) {
            const s = spot(i * 4);
            pulse(s[0], s[1], 0.8);
        }
    }

    function reset() {
        letters = 0;
        message = "";
        awake = busy = leaving = false;
        fx.launch = 0;
        fx.failAt = -9;
    }

    onThemeChanged: {
        ease = 1;
        frames = spent = 0;
        reset();
        fx.count = 0;
        wakeValue = 0;
        for (let i = 0; i < 8; i++)
            fx["p" + i] = Qt.vector4d(0, 0, 0, 0);
    }

    FontLoader {
        id: face
        source: scene.theme.file ? Qt.resolvedUrl(scene.rootDir + "fonts/" + scene.theme.file) : ""
    }
    Timer {
        interval: 15000
        repeat: true
        running: true
        onTriggered: scene.clockDate = new Date()
    }

    // Video designs only: the still picture shows until the video runs (and stays if it cannot)
    Item {
        id: film
        anchors.fill: parent
        visible: !!scene.theme.video

        Image {
            anchors.fill: parent
            source: scene.theme.video ? Qt.resolvedUrl(scene.rootDir + "video/" + scene.theme.video + ".jpg") : ""
            fillMode: Image.PreserveAspectCrop
        }
        Loader {
            anchors.fill: parent
            active: !!scene.theme.video
            source: "VideoLayer.qml"
            onLoaded: item.file = Qt.binding(() => scene.theme.video ? Qt.resolvedUrl(scene.rootDir + "video/" + scene.theme.video + ".mp4") : "")
        }
    }
    ShaderEffectSource {
        id: filmPicture
        sourceItem: scene.theme.video ? film : null
        hideSource: true
        visible: false
        textureSize: Qt.size(Math.max(2, Math.round(scene.width * scene.detail)), Math.max(2, Math.round(scene.height * scene.detail)))
    }

    ShaderEffect {
        id: fx

        property variant src: filmPicture

        property real time: 40
        property real aspect: width / Math.max(1, height)
        property real wake: scene.wake
        property real count: 0
        property real busy: 0
        property real fail: 0
        property real failAt: -9
        property real launch: 0
        property vector2d mouse: Qt.vector2d(0.58, 0.64)
        property vector4d p0
        property vector4d p1
        property vector4d p2
        property vector4d p3
        property vector4d p4
        property vector4d p5
        property vector4d p6
        property vector4d p7

        anchors.fill: parent
        fragmentShader: Qt.resolvedUrl(scene.rootDir + (scene.theme.shader ?? ("built/" + scene.theme.id + ".qsb")))
        layer.enabled: true
        layer.smooth: true
        layer.textureSize: Qt.size(Math.max(2, Math.round(width * scene.detail * scene.sharpness * scene.ease * (scene.theme.detail ?? 1))), Math.max(2, Math.round(height * scene.detail * scene.sharpness * scene.ease * (scene.theme.detail ?? 1))))

        Timer {
            id: tick
            interval: 16
            repeat: true
            running: scene.visible
            property real last: 0
            onTriggered: {
                const now = Date.now(), dt = Math.min(0.05, tick.last ? (now - tick.last) / 1000 : 0.016), ease = s => 1 - Math.exp(-dt * s);
                tick.last = now;
                fx.time += dt;
                scene.spent += dt;
                if (++scene.frames === 40) {
                    if (scene.spent / 40 > 0.0195 && scene.ease > 0.6)
                        scene.ease *= 0.88;
                    scene.frames = scene.spent = 0;
                }
                scene.wakeValue += ((scene.awake ? 1 : 0) - scene.wakeValue) * ease(5);
                fx.busy += ((scene.busy ? 1 : 0) - fx.busy) * ease(9);
                const goal = scene.leaving ? 11 : scene.letters, gap = goal - fx.count;
                fx.count += Math.sign(gap) * Math.min(Math.abs(gap), dt * (gap < 0 ? 16 : Math.max(5, gap * 6)));
                const f = fx.time - fx.failAt;
                fx.fail = f < 0 ? 0 : f < 0.16 ? f / 0.16 : f < 0.9 ? 1 : Math.max(0, 1 - (f - 0.9) / 1.1);
                if (scene.leaving)
                    fx.launch = Math.min(1, fx.launch + dt / scene.theme.tail);
                fx.mouse = Qt.vector2d(fx.mouse.x + (scene.targetX - fx.mouse.x) * ease(6), fx.mouse.y + (scene.targetY - fx.mouse.y) * ease(6));
            }
        }
    }

    // Star Sword only: a simple sword for the app preview (the real page draws its own)
    Repeater {
        model: scene.theme.spots === "sword" ? [[0, 1], [2, 1], [1, 3], [1, 4], [1, 5], [4, 6], [5, 7], [6, 8], [7, 9], [8, 10], [9, 10]] : []

        Rectangle {
            required property var modelData
            readonly property var a: scene.swordShape[modelData[0]]
            readonly property var b: scene.swordShape[modelData[1]]
            readonly property real r: 0.225 * scene.height
            x: scene.width / 2 + a[0] * r
            y: scene.height * 0.4 - a[1] * r
            width: Math.hypot(b[0] - a[0], b[1] - a[1]) * r
            height: 2 * scene.u
            transformOrigin: Item.Left
            rotation: Math.atan2(a[1] - b[1], b[0] - a[0]) * 180 / Math.PI
            color: "#d5efd6"
            antialiasing: true
            opacity: Math.max(0, Math.min(1, fx.count - Math.max(modelData[0], modelData[1]))) * (1 - fx.launch)
        }
    }

    component Words: Column {
        property real cx
        property real cy
        x: scene.theme.align === "center" ? scene.width * cx - width / 2 : Math.min(scene.width * cx, scene.width - width - 24 * scene.u)
        y: scene.height * cy - height / 2
        spacing: 8 * scene.u
    }
    readonly property real out: Math.max(0, 1 - fx.launch * 5)

    Words {
        cx: scene.theme.idle[0] + (scene.theme.awake[0] - scene.theme.idle[0]) * scene.wake
        cy: scene.theme.idle[1] + (scene.theme.awake[1] - scene.theme.idle[1]) * scene.wake
        opacity: scene.out

        Text {
            x: scene.theme.align === "center" ? (parent.width - width) / 2 : 0
            text: Qt.formatDateTime(scene.clockDate, "h:mm AP").split(" ")[0]
            color: scene.theme.ink
            lineHeight: 0.86
            font {
                family: scene.theme.file ? face.font.family : "Rubik"
                weight: scene.theme.weight
                pixelSize: Math.max(1, (scene.theme.idle[2] + (scene.theme.awake[2] - scene.theme.idle[2]) * scene.wake) * scene.u)
            }
        }
        Text {
            x: scene.theme.align === "center" ? (parent.width - width) / 2 : 0
            text: Qt.formatDateTime(scene.clockDate, "dddd, d MMMM")
            color: scene.theme.soft
            font { family: "Rubik"; pixelSize: Math.max(1, 17 * scene.u) }
        }
    }
    Words {
        cx: scene.theme.greet[0]
        cy: scene.theme.greet[1] + (1 - scene.wake) * 0.03
        opacity: scene.wake * scene.out

        Text {
            x: scene.theme.align === "center" ? (parent.width - width) / 2 : 0
            readonly property int h: scene.clockDate.getHours()
            text: (h < 5 ? "Still up, " : h < 12 ? "Good morning, " : h < 17 ? "Good afternoon, " : "Good evening, ") + scene.displayName
            color: scene.theme.ink
            font { family: scene.theme.file ? face.font.family : "Rubik"; weight: scene.theme.weight; pixelSize: Math.max(1, 30 * scene.u) }
        }
        Text {
            x: scene.theme.align === "center" ? (parent.width - width) / 2 : 0
            text: scene.busy ? "Checking" : scene.message ? scene.message : scene.capsLock ? "Caps Lock is on" : scene.letters ? "Enter to unlock" : "Type your password"
            color: scene.busy ? scene.theme.soft : scene.message || scene.capsLock ? scene.theme.bad : scene.theme.soft
            font { family: "Rubik"; pixelSize: Math.max(1, 17 * scene.u) }
        }
    }
}
