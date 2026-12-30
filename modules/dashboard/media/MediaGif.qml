import QtQuick
import qs.components

Item {
    id: root

    signal clicked

    implicitWidth: icon.implicitWidth
    implicitHeight: icon.implicitHeight

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onClicked: root.clicked()

        MaterialIcon {
            id: icon

            anchors.centerIn: parent
            text: "visibility"
        }
    }
}
