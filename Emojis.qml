import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "EmojiSearch.js" as EmojiSearch

Item {
  id: root

  property var shell: null
  property var manifest: null

  property bool opened: false
  property string filterText: ""
  property int selectedIndex: 0
  property bool cursorActive: false
  property var emojis: []
  property bool emojisLoaded: false
  property var filteredEmojis: []

  // Recently picked emojis, newest first. Shown above the full list while the
  // search is empty; the last row is padded with spacers so "all" starts on a
  // fresh row.
  property string recentPath: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/omarchy/emoji-recents.json"
  property var recents: []
  property var preferences: ({})
  readonly property int recentLimit: countSetting(preferences.recentLimit, 48)
  readonly property int recentRows: countSetting(preferences.recentRows, 3)
  readonly property real touchpadScrollFactor: positiveSetting(preferences.touchpadScrollFactor, Style.touchpadScrollFactor)
  readonly property real wheelScrollRows: positiveSetting(preferences.wheelScrollRows, 3)
  readonly property int emojiSize: Number.isInteger(preferences.emojiSize)
    && preferences.emojiSize >= 12 && preferences.emojiSize <= 96
    ? Style.space(preferences.emojiSize) : Style.font.display
  readonly property string emojiFontFamily: preferences.useAppleEmojis === true
    && Qt.fontFamilies().includes("Apple Color Emoji") ? "Apple Color Emoji" : fontFamily
  property bool showingRecents: false

  // Shares the [menu] surface tokens — themes that style the menu also
  // style emojis. Selected-cell colors composed in the
  // singleton so consumers drop them straight into Rectangle bindings.
  property color background: Commons.Color.menu.background
  property color foreground: Commons.Color.menu.text
  property color border: Commons.Color.menu.border
  property var borderSpec: Border.surfaceSpec("menu", "border", border, Math.max(1, Style.space(2)))
  property color scrim: Commons.Color.menu.scrim
  property color selectedBackground: Commons.Color.menu.selectedBackground
  property color selectedText: Commons.Color.menu.selectedText
  readonly property int cornerRadius: Style.cornerRadius
  property string fontFamily: Style.font.menuFamily
  property int contentMargin: Style.spacing.panelPadding
  property int headerHeight: Math.max(Style.space(34), Style.font.title + Style.spacing.controlPaddingY * 2)
  property int contentSpacing: Style.spacing.md
  property int cardWidth: Math.min(Style.space(400), panel.width - Style.gapsOut * 2)
  property int cardHeight: Math.min(Style.space(500), panel.height - Style.gapsOut * 2)

  readonly property int cellSize: emojiSize + Math.max(Style.spacing.md, Style.space(44) - Style.font.display)
  property int columns: Math.max(1, Math.floor((cardWidth - contentMargin * 2) / cellSize))
  // The overlay window has no size until it is shown, so the first rebuild
  // on open sees one column; lay the recents rows out again once it does.
  onColumnsChanged: if (root.opened) root.rebuildDisplay()

  function open(payloadJson) {
    root.opened = true
    root.filterText = ""
    root.selectedIndex = 0
    root.cursorActive = true
    root.rebuildDisplay()
    Qt.callLater(function() { keyCatcher.forceActiveFocus() })
  }

  function close() {
    root.opened = false
  }

  function dismiss() {
    root.opened = false
    if (root.shell && typeof root.shell.hide === "function")
      root.shell.hide((root.manifest && root.manifest.id) || "omarchy.emojis")
  }

  function toggle() {
    if (root.opened) root.dismiss()
    else root.open("{}")
  }

  function loadEmojis(raw) {
    root.emojis = EmojiSearch.parseEmojis(raw)
    root.emojisLoaded = true
    if (root.opened) root.rebuildDisplay()
  }

  function countSetting(value, fallback) {
    return Number.isInteger(value) && value >= 0 && value <= 2147483647 ? value : fallback
  }

  function positiveSetting(value, fallback) {
    return Number.isFinite(value) && value > 0 ? value : fallback
  }

  function scrollDelta(event) {
    return event.pixelDelta.y * root.touchpadScrollFactor
      || event.angleDelta.y / 120 * root.cellSize * root.wheelScrollRows
  }

  function loadPreferences(raw) {
    var data
    try { data = JSON.parse(raw) } catch (e) {}
    root.preferences = data && typeof data === "object" ? data : {}
    if (root.opened) root.rebuildDisplay()
  }

  function loadRecents(raw) {
    var data = []
    try { data = JSON.parse(String(raw || "[]")) } catch (e) {}
    root.recents = Array.isArray(data) ? data.filter(function(x) { return typeof x === "string" && x }) : []
    if (root.opened) root.rebuildDisplay()
  }

  function rememberRecent(emoji) {
    var next = [emoji].concat(root.recents.filter(function(x) { return x !== emoji }))
    root.recents = next.slice(0, root.recentLimit)
    recentFile.setText(JSON.stringify(root.recents) + "\n")
  }

  function isSpacer(index) {
    var item = root.filteredEmojis[index]
    return !item || !!item.spacer
  }

  // Move off a spacer cell, stepping in `step` direction (wrapping).
  function selectable(index, step) {
    var count = root.filteredEmojis.length
    for (var i = 0; i < count && isSpacer(index); i++)
      index = (index + step + count) % count
    return index
  }

  function rebuildDisplay() {
    pointerGate.reset()
    var out = EmojiSearch.filterEmojis(root.emojis, root.filterText, root.emojis.length, root.recents.slice(0, root.recentLimit))
    var visibleLimit = Math.min(root.recentLimit, root.columns * root.recentRows)
    root.showingRecents = !root.filterText && visibleLimit > 0 && root.recents.length > 0
    if (root.showingRecents) {
      var shown = root.recents.slice(0, visibleLimit).map(function(e) { return { e: e, recent: true } })
      while (shown.length % root.columns !== 0) shown.push({ e: "", spacer: true })
      shown[shown.length - root.columns].divider = true
      out = shown.concat(out)
    }
    root.filteredEmojis = out

    if (out.length === 0) selectedIndex = 0
    else if (selectedIndex >= out.length) selectedIndex = out.length - 1
    else if (selectedIndex < 0) selectedIndex = 0
    cursorActive = out.length > 0

    Qt.callLater(function() {
      if (root.filteredEmojis.length > 0) resultGrid.positionViewAtIndex(root.selectedIndex, GridView.Contain)
    })
  }

  function select(delta) {
    var count = root.filteredEmojis.length
    if (count === 0) return
    pointerGate.reset()
    if (!cursorActive) {
      cursorActive = true
      selectedIndex = delta < 0 ? count - 1 : 0
    } else {
      selectedIndex = (selectedIndex + delta + count) % count
    }
    selectedIndex = selectable(selectedIndex, delta < 0 ? -1 : 1)
    resultGrid.positionViewAtIndex(selectedIndex, GridView.Contain)
  }

  function selectRow(delta) {
    var count = root.filteredEmojis.length
    if (count === 0) return
    pointerGate.reset()
    if (!cursorActive) {
      cursorActive = true
      selectedIndex = delta < 0 ? count - 1 : 0
      resultGrid.positionViewAtIndex(selectedIndex, GridView.Contain)
      return
    }
    var newIndex = selectedIndex + delta * columns
    if (newIndex < 0) newIndex = 0
    if (newIndex >= count) newIndex = count - 1
    selectedIndex = selectable(newIndex, -1)
    resultGrid.positionViewAtIndex(selectedIndex, GridView.Contain)
  }

  function selectPage(delta) {
    var count = root.filteredEmojis.length
    if (count === 0) return
    pointerGate.reset()
    if (!cursorActive) {
      cursorActive = true
      selectedIndex = delta < 0 ? count - 1 : 0
      resultGrid.positionViewAtIndex(selectedIndex, GridView.Contain)
      return
    }
    var visibleRows = Math.max(1, Math.floor(resultGrid.height / cellSize))
    var newIndex = selectedIndex + delta * columns * visibleRows
    if (newIndex < 0) newIndex = 0
    if (newIndex >= count) newIndex = count - 1
    selectedIndex = selectable(newIndex, -1)
    resultGrid.positionViewAtIndex(selectedIndex, GridView.Contain)
  }

  function setFilter(nextFilter) {
    root.filterText = nextFilter
    root.selectedIndex = 0
    root.cursorActive = true
    root.rebuildDisplay()
  }

  function activateIndex(index) {
    if (index < 0 || index >= root.filteredEmojis.length || isSpacer(index)) return
    root.applySelected(root.filteredEmojis[index].e)
  }

  function applySelected(emoji) {
    if (!emoji) return
    root.rememberRecent(emoji)
    root.dismiss()
    Quickshell.execDetached(["bash", decodeURIComponent(Qt.resolvedUrl("scripts/insert.sh").toString().replace(/^file:\/\//, "")), emoji])
  }

  PointerMoveGate {
    id: pointerGate
    referenceItem: card
  }

  FileView {
    path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/omarchy/emoji-picker.json"
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.loadPreferences(text())
    onLoadFailed: root.loadPreferences("{}")
  }

  FileView {
    id: recentFile
    path: root.recentPath
    atomicWrites: true
    printErrors: false
    watchChanges: true
    onFileChanged: reload()
    onLoaded: root.loadRecents(text())
    onLoadFailed: root.loadRecents("[]")
  }

  FileView {
    path: Qt.resolvedUrl("emojis.json").toString()
    onLoaded: root.loadEmojis(text())
  }
  OverlayWindow {
    id: panel
    shown: root.opened
    WlrLayershell.namespace: "omarchy-emojis"

    Rectangle {
      anchors.fill: parent
      color: root.scrim
    }

    MouseArea {
      anchors.fill: parent
      onClicked: root.dismiss()
    }

    BorderSurface {
      id: card
      width: root.cardWidth
      height: root.cardHeight
      radius: root.cornerRadius
      anchors.centerIn: parent
      color: root.background
      borderSpec: root.borderSpec
      padding: root.contentMargin

      MouseArea { anchors.fill: parent; onClicked: {} }

      Item {
        id: keyCatcher
        anchors.fill: parent
        focus: true

        Keys.priority: Keys.BeforeItem
        Keys.onPressed: function(event) {
          if (event.key === Qt.Key_Escape) {
            if (root.filterText) root.setFilter("")
            else root.dismiss()
            event.accepted = true
          } else if (Util.editsFilter(event, root.filterText)) {
            root.setFilter(Util.editedFilter(event, root.filterText))
            event.accepted = true
          } else if (Util.readingKey(event) === Qt.Key_Left) {
            root.select(-1)
            event.accepted = true
          } else if (Util.readingKey(event) === Qt.Key_Right) {
            root.select(1)
            event.accepted = true
          } else if (event.key === Qt.Key_Up) {
            root.selectRow(-1)
            event.accepted = true
          } else if (event.key === Qt.Key_Down) {
            root.selectRow(1)
            event.accepted = true
          } else if (event.key === Qt.Key_PageUp) {
            root.selectPage(-1)
            event.accepted = true
          } else if (event.key === Qt.Key_PageDown) {
            root.selectPage(1)
            event.accepted = true
          } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (root.cursorActive) root.activateIndex(root.selectedIndex)
            else if (root.filteredEmojis.length > 0) root.cursorActive = true
            event.accepted = true
          } else if (event.text && event.text.length === 1 && event.text.charCodeAt(0) >= 32 && event.text.charCodeAt(0) !== 127) {
            root.setFilter(root.filterText + event.text)
            event.accepted = true
          }
        }
      }

      Column {
        anchors.fill: parent
        anchors.topMargin: card.contentTopInset
        anchors.rightMargin: card.contentRightInset
        anchors.bottomMargin: card.contentBottomInset
        anchors.leftMargin: card.contentLeftInset
        spacing: root.contentSpacing

        Rectangle {
          width: parent.width
          height: root.headerHeight
          radius: root.cornerRadius
          color: "transparent"

          Text {
            textFormat: Text.PlainText
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            text: root.filterText || Commons.I18n.t("emojis.search")
            color: root.foreground
            opacity: root.filterText ? 1 : 0.58
            font.family: root.fontFamily
            font.pixelSize: Style.font.heading
            elide: Text.ElideRight
          }
        }

        Item {
          width: parent.width
          height: parent.height - root.headerHeight - root.contentSpacing

          GridView {
            id: resultGrid
            objectName: "emojiGrid"
            anchors.fill: parent
            model: root.filteredEmojis
            clip: true
            cellWidth: root.cellSize
            cellHeight: root.cellSize
            boundsBehavior: Flickable.StopAtBounds

            header: Text {
              visible: root.showingRecents
              id: recentHeader
              FontMetrics { id: headerMetrics; font: recentHeader.font }
              height: root.showingRecents ? Math.ceil(headerMetrics.height) + Style.spacing.sm : 0
              width: resultGrid.width
              textFormat: Text.PlainText
              text: "Recent"
              color: root.foreground
              opacity: 0.58
              font.family: root.fontFamily
              font.pixelSize: Style.font.body
            }

            WheelHandler {
              acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
              target: null
              onWheel: function(event) {
                var delta = root.scrollDelta(event)
                if (delta === 0) return
                pointerGate.reset()
                var bottom = resultGrid.originY + Math.max(0, resultGrid.contentHeight - resultGrid.height)
                resultGrid.contentY = Math.max(resultGrid.originY, Math.min(bottom, resultGrid.contentY - delta))
                event.accepted = true
              }
            }

            delegate: Rectangle {
              required property int index
              required property var modelData

              readonly property bool spacer: !!modelData.spacer
              readonly property bool hasCursor: !spacer && root.cursorActive && index === root.selectedIndex

              width: root.cellSize
              height: root.cellSize
              radius: root.cornerRadius
              color: hasCursor ? root.selectedBackground : "transparent"

              Rectangle {
                visible: !!parent.modelData.divider
                anchors.bottom: parent.bottom
                width: resultGrid.width
                height: Math.max(1, Style.space(1))
                color: root.foreground
                opacity: 0.45
              }

              Text {
                textFormat: Text.PlainText
                text: parent.modelData.e
                font.family: root.emojiFontFamily
                font.pixelSize: root.emojiSize
                anchors.centerIn: parent
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
              }

              MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                enabled: !parent.spacer
                onPositionChanged: function(mouse) {
                  if (!pointerGate.moved(mouseArea, mouse)) return
                  root.cursorActive = true
                  root.selectedIndex = index
                }
                onClicked: {
                  root.cursorActive = true
                  root.selectedIndex = index
                  root.activateIndex(index)
                }
              }
            }
          }

          Column {
            anchors.centerIn: parent
            width: parent.width - 2 * root.contentMargin
            spacing: Style.space(8)
            visible: root.emojisLoaded && root.filteredEmojis.length === 0

            Text {
              text: "󰈉"
              color: root.selectedText
              opacity: 0.8
              font.family: root.fontFamily
              font.pixelSize: Style.font.displayLarge
              horizontalAlignment: Text.AlignHCenter
              width: parent.width
            }

            Text {
              textFormat: Text.PlainText
              text: Commons.I18n.t("emojis.noMatches").arg(root.filterText)
              color: root.foreground
              opacity: 0.7
              font.family: root.fontFamily
              font.pixelSize: Style.font.title
              horizontalAlignment: Text.AlignHCenter
              width: parent.width
              elide: Text.ElideRight
            }
          }
        }
      }
    }
  }
}
