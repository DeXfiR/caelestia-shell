import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.utils

Item {
    id: root

    required property ScreenState screenState

    AnimLoader {
        anchors.fill: parent
        anchors.bottomMargin: buttons.height

        sourceComp: screenState.mediaShowGif ? gifView : lyricsView
    }

    Component {
        id: lyricsView

        Item {
            enabled: !screenState.mediaShowGif // no clicks while fading out

            ColumnLayout {
                anchors.fill: parent
                anchors.leftMargin: Tokens.padding.medium
                spacing: Tokens.spacing.medium

                RowLayout {
                    Layout.bottomMargin: -Tokens.spacing.medium
                    spacing: Tokens.spacing.medium
                    z: 1

                    MaterialIcon {
                        Layout.topMargin: Math.round(fontInfo.pointSize * 0.12)
                        text: "lyrics"
                        fontStyle: Tokens.font.icon.medium
                    }

                    StyledText {
                        Layout.fillWidth: true
                        text: Tr.tr("Lyrics")
                        font: Tokens.font.title.medium
                    }

                    LyricsInfo {}
                }

                LyricList {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }
            }
        }
    }

    Component {
        id: gifView

        Item {
            AnimatedImage {
                anchors.fill: parent
                anchors.bottomMargin: Tokens.spacing.medium

                playing: Players.active?.isPlaying ?? false
                source: Paths.absolutePath(Config.paths.mediaGif)
                asynchronous: true
                fillMode: AnimatedImage.PreserveAspectFit
            }
        }
    }

    RowLayout {
        id: buttons

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        IconTextButton {
            id: playerButton

            Layout.fillWidth: true

            type: TextButton.Tonal
            checked: playerMenu.expanded
            disabled: !Players.list.length

            icon: playerMenu.active?.activeIcon ?? "music_off"
            text: playerMenu.active?.activeText ?? Tr.trCtx("No players", "no media players active")

            onClicked: playerMenu.expanded = !playerMenu.expanded

            label.Layout.maximumWidth: playerButton.width
            - playerButton.iconLabel.implicitWidth
            - playerButton.spacing
            - playerButton.horizontalPadding * 2

            label.elide: Text.ElideRight
        }

        IconButton {
            type: IconButton.Tonal

            Layout.preferredHeight: playerButton.height
            Layout.preferredWidth: playerButton.height

            icon: "lyrics"
            checked: !root.screenState.mediaShowGif

            onClicked: root.screenState.mediaShowGif = !root.screenState.mediaShowGif
        }
    }

    Menu {
        id: playerMenu

        attachTo: playerButton
        attachSideY: Menu.Top
        thisSideY: Menu.Bottom
        marginY: -Tokens.spacing.small

        items: playerList.instances
        active: items.find(m => m.modelData === Players.active) ?? items[0] ?? null

        onItemSelected: item => Players.manualActive = (item as PlayerItem).modelData
    }

    Variants {
        id: playerList

        model: Players.list

        PlayerItem {}
    }

    component PlayerItem: MenuItem {
        required property MprisPlayer modelData

        icon: modelData === Players.active ? "check" : ""
        text: Players.getIdentity(modelData)
        activeIcon: "animated_images"
    }
}
