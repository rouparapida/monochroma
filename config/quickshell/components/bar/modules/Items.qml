import QtQuick
import QtQuick.Layouts

Item {
    id: root

    default property alias content: iconLayout.data

    property int itemSpacing: 10

    implicitWidth: iconLayout.implicitWidth
    implicitHeight: 26

    RowLayout {
        id: iconLayout

        anchors.centerIn: parent
        spacing: root.itemSpacing

        Network {}
        Volume {}
        Brightness {}
        Notifications {}
        Battery {}
    }
}