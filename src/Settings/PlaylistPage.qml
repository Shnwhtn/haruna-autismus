/*
 * SPDX-FileCopyrightText: 2020 George Florea Bănuș <georgefb899@gmail.com>
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import org.kde.ki18n
import org.kde.kirigami as Kirigami

import org.kde.haruna
import org.kde.haruna.settings

SettingsBasePage {
    id: root

    GridLayout {
        id: content
        columns: 2

        // Top checkbox - LEFT aligned (special case)
        CheckBox {
            id: disablePlaylistCheckBox
            checked: PlaylistSettings.disablePlaylist
            onClicked: {
                PlaylistSettings.disablePlaylist = checked
                PlaylistSettings.save()
            }

            text: checked ? KI18n.i18nc("@option:check", "Disable playlist functionality") : 
                      KI18n.i18nc("@option:check", "Enable playlist functionality")
            ToolTip {
                text: KI18n.i18nc("@info:tooltip", "Enable or disable all playlist functionality")
                delay: HarunaApp.isAltKeyPressed ? 0 : Kirigami.Units.toolTipDelay
                visible: disablePlaylistCheckBox.hovered
                         && (GeneralSettings.showExplanatoryToolTips || HarunaApp.isAltKeyPressed)
            }

            Layout.columnSpan: 2  // Full width for top checkbox
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }

        // Position dropdown - disabled when checkbox is checked
        RowLayout {
            enabled: !disablePlaylistCheckBox.checked
            Label {
                text: KI18n.i18nc("@label:listbox", "Position")
                Layout.fillWidth: true
            }

            ComboBox {
                id: positionComboBox
                textRole: "text"
                valueRole: "value"
                model: ListModel {
                    id: positionModel
                }
                Component.onCompleted: {
                    const left = {
                        text: KI18n.i18nc("@item:listbox playlist position", "Left"),
                        value: "left"
                    }
                    positionModel.append(left)

                    const right = {
                        text: KI18n.i18nc("@item:listbox playlist position", "Right"),
                        value: "right"
                    }
                    positionModel.append(right)

                    currentIndex = indexOfValue(PlaylistSettings.position)
                }

                onActivated: function(index) {
                    PlaylistSettings.position = model.get(index).value
                    PlaylistSettings.save()
                }
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }

        // Playlist style dropdown - disabled when checkbox is checked
        RowLayout {
            enabled: !disablePlaylistCheckBox.checked
            Label {
                text: KI18n.i18nc("@label:listbox", "Playlist style")
                Layout.fillWidth: true
            }

            ComboBox {
                id: styleComboBox
                textRole: "text"
                valueRole: "value"
                model: ListModel {
                    id: styleModel
                }
                Component.onCompleted: {
                    const defaultStyle = {
                        text: KI18n.i18nc("@item:listbox the style of the playlist", "Default"),
                        value: "default"
                    }
                    styleModel.append(defaultStyle)

                    const thumbnail = {
                        text: KI18n.i18nc("@item:listbox the style of the playlist", "With thumbnails"),
                        value: "withThumbnails"
                    }
                    styleModel.append(thumbnail)

                    currentIndex = indexOfValue(PlaylistSettings.style)
                }
                onActivated: function(index) {
                    PlaylistSettings.style = model.get(index).value
                    PlaylistSettings.save()
                }
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }

        // Playback behavior dropdown - disabled when checkbox is checked
        RowLayout {
            enabled: !disablePlaylistCheckBox.checked
            Label {
                text: KI18n.i18nc("@label:listbox", "Playback behavior")
                Layout.fillWidth: true
            }

            ComboBox {
                id: playbackBehaviorComboBox
                textRole: "text"
                valueRole: "value"
                model: ListModel {
                    id: playbackBehaviorModel
                }
                Component.onCompleted: {
                    const repeat = {
                        text: KI18n.i18nc("@item:listbox the playback behavior of the playlist", "Repeat playlist"),
                        value: "RepeatPlaylist"
                    }
                    playbackBehaviorModel.append(repeat)

                    const stopAfterLast = {
                        text: KI18n.i18nc("@item:listbox the playback behavior of the playlist", "Stop after last item"),
                        value: "StopAfterLast"
                    }
                    playbackBehaviorModel.append(stopAfterLast)

                    const repeatItem = {
                        text: KI18n.i18nc("@item:listbox the playback behavior of the playlist", "Repeat item"),
                        value: "RepeatItem"
                    }
                    playbackBehaviorModel.append(repeatItem)

                    const stopAfterItem = {
                        text: KI18n.i18nc("@item:listbox the playback behavior of the playlist", "Stop after item"),
                        value: "StopAfterItem"
                    }
                    playbackBehaviorModel.append(stopAfterItem)

                    currentIndex = indexOfValue(PlaylistSettings.playbackBehavior)
                }
                onActivated: function(index) {
                    PlaylistSettings.playbackBehavior = model.get(index).value
                    PlaylistSettings.save()
                }
            }

            ToolTipButton {
                toolTipText: KI18n.i18nc("@info:tooltip playback description",
                                       "<strong>Repeat playlist</strong>: playlist is repeated indefinitely<br>" +
                                       "<strong>Stop after last item</strong>: playback stops after the last item in the playlist<br>" +
                                       "<strong>Repeat item</strong>: current playing item is repeated indefinitely<br>" +
                                       "<strong>Stop after item</strong>: playback stops after the current playing item")
                toolTipWidth: Math.min(450, root.width)
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
        CheckBox {
            id: randomPlaybackCheckBox
            checked: PlaylistSettings.randomPlayback
            enabled: ["StopAfterLast", "RepeatPlaylist"].includes(PlaylistSettings.playbackBehavior) && !disablePlaylistCheckBox.checked
            text: KI18n.i18nc("@item:listbox the playback behavior of the playlist", "Random playback")
            onClicked: {
                PlaylistSettings.randomPlayback = checked
                PlaylistSettings.save()
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
        CheckBox {
            id: showToolbarCheckBox
            checked: PlaylistSettings.showToolbar
            enabled: !disablePlaylistCheckBox.checked
            text: KI18n.i18nc("@option:check", "Show toolbar")
            onClicked: {
                PlaylistSettings.showToolbar = checked
                PlaylistSettings.save()
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
        CheckBox {
            id: overlayVideoCheckBox
            
            checked: PlaylistSettings.overlayVideo
            text: KI18n.i18nc("@option:check", "Overlay video")
            enabled: !disablePlaylistCheckBox.checked
            onClicked: {
                PlaylistSettings.overlayVideo = checked
                PlaylistSettings.save()
            }

            ToolTip {
                text: KI18n.i18nc("@info:tooltip", "When checked the playlist goes on top of the video\nWhen unchecked the video is resized")
                delay: HarunaApp.isAltKeyPressed ? 0 : Kirigami.Units.toolTipDelay
                visible: overlayVideoCheckBox.hovered
                         && (GeneralSettings.showExplanatoryToolTips || HarunaApp.isAltKeyPressed)
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
        CheckBox {
            id: showMediaTitleCheckBox
            checked: PlaylistSettings.showMediaTitle
            text: KI18n.i18nc("@option:check", "Show media title instead of file name")
            enabled: !disablePlaylistCheckBox.checked
            onClicked: {
                PlaylistSettings.showMediaTitle = checked
                PlaylistSettings.save()
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
        CheckBox {
            id: loadSiblingsCheckBox
            checked: PlaylistSettings.loadSiblings
            text: KI18n.i18nc("@option:check", "Auto load videos from same folder")
            enabled: !disablePlaylistCheckBox.checked
            onClicked: {
                PlaylistSettings.loadSiblings = checked
                PlaylistSettings.save()
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
        CheckBox {
            id: showRowNumberCheckBox
            checked: PlaylistSettings.showRowNumber
            text: KI18n.i18nc("@option:check", "Show row number")
            enabled: !disablePlaylistCheckBox.checked
            onClicked: {
                PlaylistSettings.showRowNumber = checked
                PlaylistSettings.save()
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
        CheckBox {
            id: canToggleWithMouseCheckBox
            checked: PlaylistSettings.canToggleWithMouse
            text: KI18n.i18nc("@option:check", "Toggle with mouse")
            enabled: !disablePlaylistCheckBox.checked
            onClicked: {
                PlaylistSettings.canToggleWithMouse = checked
                PlaylistSettings.save()
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
        CheckBox {
            text: KI18n.i18nc("@option:check", "Increase font size when fullscreen")
            checked: PlaylistSettings.bigFontFullscreen
            enabled: !disablePlaylistCheckBox.checked
            onClicked: {
                PlaylistSettings.bigFontFullscreen = checked
                PlaylistSettings.save()
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
        CheckBox {
            id: rememberStateCheckBox

            checked: PlaylistSettings.rememberState
            text: KI18n.i18nc("@option:check", "Remember last playlist state")
            enabled: !disablePlaylistCheckBox.checked
            onClicked: {
                PlaylistSettings.rememberState = checked
                PlaylistSettings.save()
            }

            ToolTip {
                text: KI18n.i18nc("@info:tooltip", "When checked the playlist state (visible/hidden) "
                            + "is remembered across launches")
                delay: HarunaApp.isAltKeyPressed ? 0 : Kirigami.Units.toolTipDelay
                visible: rememberStateCheckBox.hovered
                         && (GeneralSettings.showExplanatoryToolTips || HarunaApp.isAltKeyPressed)
            }
        }

        Item { Layout.preferredWidth: 1; Layout.preferredHeight: 1 }
        CheckBox {
            id: openWithSingleClickCheckBox
            checked: PlaylistSettings.openWithSingleClick
            text: KI18n.i18nc("@option:check", "Open items with single click")
            enabled: !disablePlaylistCheckBox.checked
            onClicked: {
                PlaylistSettings.openWithSingleClick = checked
                PlaylistSettings.save()
            }
        }

        Item {
            Layout.preferredWidth: Kirigami.Units.gridUnit
            Layout.preferredHeight: Kirigami.Units.gridUnit
        }
    }
}
