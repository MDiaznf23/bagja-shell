import QtQuick
import QtQuick.Shapes

ShapePath {
  property string d: "M0 0"
  strokeWidth: -1
  fillRule: ShapePath.WindingFill
  PathSvg { path: d }
}
