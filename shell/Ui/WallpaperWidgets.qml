import QtQuick
import qs.Commons

// Use the drawing's coordinates, including the part cropped off screen.
// PlacedWidgets measures both offsets and sizes in Style.space units.
Loader {
  id: root

  required property string path
  required property var config
  required property date now

  readonly property var widgets: Util.widgetList(config?.widgets?.[path.slice(path.lastIndexOf("/") + 1)])
  active: widgets.length > 0 && width > 0 && height > 0
  anchors.centerIn: parent
  width: Style.space(config?.size?.[0] || 0)
  height: Style.space(config?.size?.[1] || 0)
  scale: active ? Math.max(parent.width / width, parent.height / height) : 1

  sourceComponent: Item {
    PlacedWidgets {
      model: root.widgets
      now: root.now
    }
  }
}
