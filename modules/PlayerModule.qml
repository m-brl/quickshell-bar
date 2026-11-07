import QtQuick
import QtQuick.Layouts
import QtQuick.Effects

import Quickshell
import Quickshell.Widgets

import "../constants"
import "../services"

import "../utils.js" as Utils

Item {
    id: root
    required property PlayerService playerService
    anchors.fill: parent

    Item {
        anchors.fill: parent
        anchors.topMargin: 5
        anchors.bottomMargin: 5
        anchors.leftMargin: 10
        anchors.rightMargin: 10

        RowLayout { // player name
            anchors.fill: parent
            spacing: 5

            Rectangle {
                Layout.fillHeight: true
                Layout.preferredWidth: 40
                color: "transparent"

                ClippingWrapperRectangle {
                    id: disk
                    anchors.fill: parent
                    radius: 20
                    Image {
                        anchors.fill: parent
                        source: root.playerService.artUrl
                        fillMode: Image.PreserveAspectCrop
                        visible: true
                    }
                }
            }

            Rectangle {
                Layout.fillHeight: true
                Layout.fillWidth: true
                color: "transparent"

                ColumnLayout {
                    anchors.fill: parent
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: "transparent"

                        Text {
                            anchors.left: parent.left
                            anchors.top: parent.top
                            text: root.playerService.available ? Utils.sliceText(root.playerService.title, 7) + " - " +
                                Utils.sliceText(root.playerService.artists, 5) : "No Player"

                            color: "#88c0d0"
                            font.pixelSize: 14
                            font.bold: true
                            font.family: Theme.fontFamily
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.playerService.raise()
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: "transparent"

                        Text {
                            anchors.left: parent.left
                            anchors.bottom: parent.bottom
                            text: root.playerService.available ?
                                Utils.getMinute(root.playerService.position) + ":" + Utils.getSecond(root.playerService.position) + " / "
                                + Utils.getMinute(root.playerService.length) + ":" + Utils.getSecond(root.playerService.length) : "0:00"

                            color: Theme.text
                            font.pixelSize: 14
                            font.family: Theme.fontFamily
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.playerService.raise()
                        }
                    }

                }
            }

            RowLayout {
                Layout.fillHeight: true
                Layout.fillWidth: true
                spacing: 2

                Rectangle { // previous
                    Layout.fillHeight: true
                    Layout.preferredWidth: 15
                    Layout.topMargin: 1
                    Layout.bottomMargin: 1

                    color: clickArea0.containsMouse ? Theme.base1 : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "\udb81\udcae"
                        color: root.playerService.canGoPrevious ? Theme.text : "grey"
                        font.pixelSize: 18
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        id: clickArea0
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.playerService.previous()
                    }
                }

                Rectangle { // play-pause
                    Layout.fillHeight: true
                    Layout.preferredWidth: 15
                    Layout.topMargin: 1
                    Layout.bottomMargin: 1
                    color: clickArea2.containsMouse ? Theme.base1 : "transparent"


                    Text {
                        anchors.centerIn: parent
                        text: root.playerService.isPlaying ? "\udb80\udfe4" : "\udb81\udc0a"
                        color: root.playerService.canTogglePlaying ? Theme.text : "grey"
                        font.pixelSize: 18
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        id: clickArea2
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.playerService.togglePlaying()
                    }
                }

                Rectangle { // next
                    Layout.fillHeight: true
                    Layout.preferredWidth: 15
                    Layout.topMargin: 1
                    Layout.bottomMargin: 1
                    Layout.rightMargin: 1
                    radius: 6

                    color: clickArea3.containsMouse ? Theme.base1 : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "\udb81\udcad"
                        color: root.playerService.canGoNext ? Theme.text : "grey"
                        font.pixelSize: 18
                        font.family: "JetBrainsMono Nerd Font"
                    }
                    MouseArea {
                        id: clickArea3
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.playerService.next()
                    }
                }
            }
        }
    }
}
