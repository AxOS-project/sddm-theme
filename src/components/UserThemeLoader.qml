import QtQuick
import Qt.labs.folderlistmodel
import SleexUiKit.Appearance

Item {
    id: root
    visible: false

    property string username: ""
    property string baseDir: "/var/lib/axos-sddm"
    property string defaultWallpaper: ""

    property string wallpaperSource: defaultWallpaper

    readonly property string _userDir: root.username.length > 0 ? (root.baseDir + "/" + root.username) : ""

    onUsernameChanged: applyTheme()
    Component.onCompleted: applyTheme()

    FolderListModel {
        id: userFilesModel
        folder: root._userDir.length > 0 ? ("file://" + root._userDir) : ""
        showDirs: false
        showDotAndDotDot: false
        nameFilters: ["wallpaper.*", "disabled"]

        onStatusChanged: {
            if (status === FolderListModel.Ready) {
                root.applyTheme()
            }
        }
        onCountChanged: root.applyTheme()
    }

    function resetToDefaults() {
        Appearance.themeLoader.filePath = ""
        root.wallpaperSource = root.defaultWallpaper
    }

    function applyTheme() {
        if (root._userDir.length === 0) {
            resetToDefaults()
            return
        }

        if (userFilesModel.status !== FolderListModel.Ready) {
            return
        }

        let foundWallpaper = ""
        for (let i = 0; i < userFilesModel.count; i++) {
            const fileName = userFilesModel.get(i, "fileName")
            if (fileName === "disabled") {
                resetToDefaults()
                return
            }
            if (foundWallpaper.length === 0 && fileName.startsWith("wallpaper.")) {
                foundWallpaper = userFilesModel.get(i, "filePath")
            }
        }

        // MaterialThemeLoader automatically resets to defaults if colors.json is missing or invalid
        Appearance.themeLoader.filePath = root._userDir + "/colors.json"
        root.wallpaperSource = foundWallpaper.length > 0 ? foundWallpaper : root.defaultWallpaper
    }
}
