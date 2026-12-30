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

    readonly property var activePlayer: playerList.instances.find(m => m.modelData === Players.active)
                                      ?? playerList.instances[0]
                                      ?? null

    ColumnLayout {
        id: layout

        anchors.fill: parent
        anchors.leftMargin: Tokens.padding.medium
        spacing: Tokens.spacing.medium

        RowLayout {
            Layout.bottomMargin: -Tokens.spacing.medium
            spacing: Tokens.spacing.medium
            z: 1

            MaterialIcon {
                visible: !root.screenState.mediaShowGif

                Layout.topMargin: Math.round(fontInfo.pointSize * 0.12)
                text: "lyrics"
                fontStyle: Tokens.font.icon.medium
            }

            StyledText {
                visible: !root.screenState.mediaShowGif

                Layout.fillWidth: true
                text: Tr.tr("Lyrics")
                font: Tokens.font.title.medium
            }

            LyricsInfo {
                visible: !root.screenState.mediaShowGif
            }
        }

        Item {
            id: contentArea

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            AnimatedImage {
                anchors.fill: parent

                opacity: root.screenState.mediaShowGif ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 400
                        easing.type: Easing.InOutCubic
                    }
                }

                playing: root.screenState.mediaShowGif && (Players.active?.isPlaying ?? false)
                speed: 1
                source: Paths.absolutePath(Config.paths.mediaGif)
                asynchronous: true
                fillMode: AnimatedImage.PreserveAspectFit
            }

            ColumnLayout {
                id: lyricsLayer

                width: parent.width
                height: parent.height

                y: root.screenState.mediaShowGif ? contentArea.height : 0

                Behavior on y {
                    NumberAnimation {
                        duration: 400
                        easing.type: Easing.InOutCubic
                    }
                }

                LyricList {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                }
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.extraSmall / 2

            IconTextButton {
                id: playerButton

                type: ButtonBase.Tonal
                isRound: true
                disabled: !Players.list.length

                icon: root.activePlayer?.activeIcon ?? "music_off"
                text: root.activePlayer?.activeText ?? Tr.trCtx("No players", "no media players active")

                onClicked: playerMenu.expanded = !playerMenu.expanded

                label.elide: Text.ElideRight
                label.maximumLineCount: 1
            }

            IconButton {
                id: gifButton

                type: ButtonBase.Tonal
                isRound: true

                icon: "lyrics"

                onClicked: root.screenState.mediaShowGif = !root.screenState.mediaShowGif
            }
        }

    }
        Menu {
            id: playerMenu

            attachTo: playerButton
            attachSideY: Menu.Top
            thisSideY: Menu.Bottom
            marginY: -Tokens.spacing.small

            items: playerList.instances
            active: root.activePlayer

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
