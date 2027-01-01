pragma ComponentBehavior: Bound
import QtQuick

// 24,000 dots following formulas, in the spirit of the Amiga demos. No figure is
// drawn: each is the shape that all of them leave as they move. Their colors are
// scales worked out from all the colors of the theme.
Item {
  id: root

  property real time: 0
  property var colors: ({})
  // Starts at the top level and steps down until the machine keeps up.
  property int level: 4
  property int fps: [24, 30, 30, 60, 60][level]
  readonly property int echoes: [0, 2, 6, 3, 6][level]
  // A lap is 24 rounds of 24 s, each a figure and then the wordmark, whose letters
  // perform one after another. It starts on the wordmark, just before the first one does.
  readonly property real lap: 576
  readonly property real elapsed: time + lap - 8.2
  readonly property real clock: elapsed % lap
  // The order of the figures and their effects change every time, and on every lap.
  property real chance: Math.random() * 40
  readonly property real seed: chance + Math.floor(elapsed / lap) % 20 * 0.37

  // The order of the letter effects.
  readonly property real deal: chance * 0.3

  // Counts the frames that reach the display, without asking for any.
  Connections {
    target: root.Window.window
    function onFrameSwapped() { pace.frames++ }
  }

  Timer {
    id: pace

    property int frames: 0
    property int slow: 0

    interval: 2000
    repeat: true
    running: root.level > 0
    onTriggered: {
      // No frames at all means the display is off, not slow. It takes two bad
      // counts in a row, so a single hiccup changes nothing.
      slow = frames > 0 && frames < root.fps * interval / 1000 * 0.65 ? slow + 1 : 0
      frames = 0
      if (slow > 1) {
        slow = 0
        root.level--
      }
    }
  }

  // A theme color as OKLab, where equal steps look equal. lift makes it lighter.
  function lab(name, spare, lift) {
    const c = Qt.color(colors[name] ?? spare)
    const f = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
    const r = f(c.r), g = f(c.g), b = f(c.b)
    const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
    const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
    const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    return Qt.vector4d(Math.min(0.2104542553 * l + 0.793617785 * m - 0.0040720468 * s + lift, 1),
      1.9779984951 * l - 2.428592205 * m + 0.4505937099 * s,
      0.0259040371 * l + 0.7827717662 * m - 0.808675766 * s, 1)
  }

  // Some themes are all greys. Those get a rainbow instead, the same one everywhere.
  readonly property bool grey: ["accent", "red", "orange", "yellow", "green", "cyan", "blue", "magenta", "brown"].every(name => {
    const c = lab(name, "#7aa2f7", 0)
    return Math.hypot(c.y, c.z) < 0.03
  })

  // Whether a display can show an OKLab color.
  function shows(l, a, b) {
    const x = Math.pow(l + 0.3963377774 * a + 0.2158037573 * b, 3)
    const y = Math.pow(l - 0.1055613458 * a - 0.0638541728 * b, 3)
    const z = Math.pow(l - 0.0894841775 * a - 1.291485548 * b, 3)
    return [4.0767416621 * x - 3.3077115913 * y + 0.2309699292 * z,
      -1.2684380046 * x + 2.6097574011 * y - 0.3413193965 * z,
      -0.0041960863 * x - 0.7034186147 * y + 1.707614701 * z].every(v => v >= 0 && v <= 1)
  }

  // Nine hues evenly spaced. Each is as light as suits it, yellow the most and violet
  // the least, and as vivid as a display can show at that lightness.
  function rainbow(place, bright) {
    const hue = 0.3 + place / 9 * 2 * Math.PI
    const l = (colors.mode === "light" ? 0.56 : 0.72) + 0.09 * Math.cos(hue - 1.9) + (bright ? 0.07 : 0)
    let vivid = 0.25
    while (vivid > 0 && !shows(l, vivid * Math.cos(hue), vivid * Math.sin(hue))) vivid -= 0.005
    return Qt.vector4d(l, vivid * Math.cos(hue), vivid * Math.sin(hue), 1)
  }

  function tone(place, name, spare, lift) {
    return grey ? rainbow(place, lift > 0 || name.startsWith("bright_")) : lab(name, spare, lift)
  }

  // The theme's colors in a ring, and above it their bright versions. Orange, the
  // accent and brown have none in a theme, so theirs is worked out.
  readonly property vector4d ring0: tone(0, "red", "#f7768e", 0)
  readonly property vector4d ring1: tone(1, "orange", "#ff9e64", 0)
  readonly property vector4d ring2: tone(2, "yellow", "#e0af68", 0)
  readonly property vector4d ring3: tone(3, "green", "#9ece6a", 0)
  readonly property vector4d ring4: tone(4, "cyan", "#7dcfff", 0)
  readonly property vector4d ring5: tone(5, "blue", "#7aa2f7", 0)
  readonly property vector4d ring6: tone(6, "accent", "#7aa2f7", 0)
  readonly property vector4d ring7: tone(7, "magenta", "#bb9af7", 0)
  readonly property vector4d ring8: tone(8, "brown", "#a9745b", 0)
  readonly property vector4d top0: tone(0, "bright_red", colors.red ?? "#c0caf5", 0)
  readonly property vector4d top1: tone(1, "orange", "#c0caf5", 0.12)
  readonly property vector4d top2: tone(2, "bright_yellow", colors.yellow ?? "#c0caf5", 0)
  readonly property vector4d top3: tone(3, "bright_green", colors.green ?? "#c0caf5", 0)
  readonly property vector4d top4: tone(4, "bright_cyan", colors.cyan ?? "#c0caf5", 0)
  readonly property vector4d top5: tone(5, "bright_blue", colors.blue ?? "#c0caf5", 0)
  readonly property vector4d top6: tone(6, "accent", "#c0caf5", 0.12)
  readonly property vector4d top7: tone(7, "bright_magenta", colors.magenta ?? "#c0caf5", 0)
  readonly property vector4d top8: tone(8, "brown", "#c0caf5", 0.12)
  readonly property vector4d white: lab("foreground", "#c0caf5", 0)

  Rectangle {
    anchors.fill: parent
    color: root.colors.background ?? "#1a1b26"
  }

  // Where each particle goes in the wordmark: a pixel for each.
  Image { id: wordmark; visible: false; source: "letters.png"; smooth: false }

  // A mesh holds at most 65535 vertices, so each draws 8000 particles: every one
  // from first on, skipping by stride.
  component Particles: ShaderEffect {
    // 0 is dots, 1 an echo of them lag seconds ago, 2 halos and glints.
    property real kind: 0
    property real lag: 0
    property real first: 0
    property real stride: 1
    // On dark themes light adds up where paths cross.
    property real cover: root.colors.mode === "light" ? 1 : kind > 0 ? 0.2 : 0.6
    property variant letters: wordmark
    property vector4d ring0: root.ring0
    property vector4d ring1: root.ring1
    property vector4d ring2: root.ring2
    property vector4d ring3: root.ring3
    property vector4d ring4: root.ring4
    property vector4d ring5: root.ring5
    property vector4d ring6: root.ring6
    property vector4d ring7: root.ring7
    property vector4d ring8: root.ring8
    property vector4d top0: root.top0
    property vector4d top1: root.top1
    property vector4d top2: root.top2
    property vector4d top3: root.top3
    property vector4d top4: root.top4
    property vector4d top5: root.top5
    property vector4d top6: root.top6
    property vector4d top7: root.top7
    property vector4d top8: root.top8
    property vector4d white: root.white
    property size view: Qt.size(width, height)
    property real clock: root.clock
    property real seed: root.seed
    property real deal: root.deal

    anchors.fill: parent
    cullMode: ShaderEffect.NoCulling
    mesh: GridMesh { resolution: Qt.size(8000 * 3 - 1, 1) }
    vertexShader: "particles.vert.qsb"
    fragmentShader: "particles.frag.qsb"
  }

  // The oldest echo is at the back.
  Repeater {
    model: 6

    Particles {
      required property int index

      visible: index >= 6 - root.echoes
      kind: 1
      lag: (6 - index) * 0.12
      first: index % 3
      stride: 3
    }
  }

  Particles {
    visible: root.level > 0
    kind: 2
    stride: 3
  }

  Repeater {
    model: 3

    Particles {
      required property int index

      first: index * 8000
    }
  }
}
