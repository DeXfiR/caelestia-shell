import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services

Item {
    required property ScreenState screenState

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

        IconTextButton {
            id: playerButton

            Layout.alignment: Qt.AlignHCenter

            type: TextButton.Tonal
            disabled: !Players.list.length

            icon: playerMenu.active?.activeIcon ?? "music_off"
            text: playerMenu.active?.activeText ?? Tr.trCtx("No players", "no media players active")

            onClicked: playerMenu.expanded = !playerMenu.expanded

            label.Layout.maximumWidth: layout.width
                - iconLabel.implicitWidth
                - spacing
                - horizontalPadding * 2

            label.elide: Text.ElideRight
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
