import QtQuick
import SleexUiKit.Widgets

Item {
    id: root

    property string source: ""
    property string fallbackSource: ""
    property int transitionDuration: 400

    property string _activeSource: ""
    property string _pendingSource: ""

    onSourceChanged: applySource(source)
    Component.onCompleted: applySource(source)

    function applySource(nextSource) {
        var target = (nextSource && nextSource.length > 0) ? nextSource : root.fallbackSource
        if (target === root._pendingSource && target === root._activeSource) {
            return
        }

        fallbackTimer.stop()
        fadeInAnim.stop()

        // First load: show directly without crossfading from empty space
        if (root._activeSource.length === 0) {
            root._pendingSource = target
            currentWallpaper.opacity = 1
            currentWallpaper.source = target

            if (currentWallpaper.isReady) {
                root._activeSource = target
            } else if (target !== root.fallbackSource) {
                fallbackTimer.start()
            }
            return
        }

        // Subsequent switches: keep previous wallpaper underneath while the new one loads
        previousWallpaper.source = root._activeSource
        root._pendingSource = target
        currentWallpaper.opacity = 0
        currentWallpaper.source = target

        if (currentWallpaper.isReady) {
            fadeInAnim.start()
        } else if (target !== root.fallbackSource) {
            fallbackTimer.start()
        }
    }

    WallpaperDisplay {
        id: previousWallpaper
        anchors.fill: parent
        visible: source.length > 0
    }

    WallpaperDisplay {
        id: currentWallpaper
        anchors.fill: parent

        onIsReadyChanged: {
            if (!isReady || source.length === 0) {
                return
            }

            fallbackTimer.stop()

            if (root._activeSource.length === 0) {
                root._activeSource = source
                opacity = 1
            } else if (source === root._pendingSource && opacity < 1) {
                fadeInAnim.start()
            }
        }
    }

    OpacityAnimator {
        id: fadeInAnim
        target: currentWallpaper
        from: 0
        to: 1
        duration: root.transitionDuration
        easing.type: Easing.InOutQuad

        onFinished: {
            root._activeSource = currentWallpaper.source
            previousWallpaper.source = ""
        }
    }

    // Fallback if a user's wallpaper is missing or unreadable by sddm
    Timer {
        id: fallbackTimer
        interval: 1500
        repeat: false
        onTriggered: {
            if (!currentWallpaper.isReady && root._pendingSource !== root.fallbackSource) {
                console.warn("[WallpaperTransition] Failed to load wallpaper:", root._pendingSource, "- falling back to default.")
                root.applySource(root.fallbackSource)
            }
        }
    }
}
