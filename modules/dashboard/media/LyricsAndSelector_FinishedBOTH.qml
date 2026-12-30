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

    Loader {
        anchors.fill: parent
        anchors.leftMargin: Tokens.padding.medium
        anchors.bottomMargin: buttons.height + Tokens.spacing.medium

        opacity: root.screenState.mediaShowGif ? 0 : 1
        active: opacity > 0                  // stays loaded during the fade
        enabled: !root.screenState.mediaShowGif   // no clicks while fading out

        Behavior on opacity {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        sourceComponent: ColumnLayout {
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

    Loader {
        anchors.fill: parent
        anchors.bottomMargin: buttons.height + Tokens.spacing.medium

        opacity: root.screenState.mediaShowGif ? 1 : 0
        active: opacity > 0

        Behavior on opacity {
            Anim {
                type: Anim.DefaultSpatial
            }
        }

        sourceComponent: AnimatedImage {
            playing: Players.active?.isPlaying ?? false
            speed: 1
            source: Paths.absolutePath(Config.paths.mediaGif)
            asynchronous: true
            fillMode: AnimatedImage.PreserveAspectFit
        }
    }

    RowLayout {
        id: buttons

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        anchors.leftMargin: Tokens.padding.medium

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

            iconLabel.animate: true
            iconLabel.fill: 1
            label.animate: true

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
