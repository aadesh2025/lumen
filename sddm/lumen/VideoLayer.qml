// Plays one silent, looping video. Kept in its own file so the other designs do not need the video software.
import QtQuick
import QtMultimedia

Item {
    id: layer
    property url file
    MediaPlayer {
        source: layer.file
        loops: MediaPlayer.Infinite
        videoOutput: out
        onSourceChanged: play()
        onErrorOccurred: (e, text) => console.warn("video:", text)
    }
    VideoOutput {
        id: out
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
    }
}
