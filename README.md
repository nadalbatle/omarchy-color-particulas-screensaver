# Color Partículas

A screensaver for [Omarchy](https://omarchy.org) in the spirit of the Amiga demos: 24,000 particles follow mathematical formulas, painted with flowing scales worked out from every color of your theme. It is [Partículas 2.0](https://github.com/nadalbatle/omarchy-particulas-2-screensaver), which uses only the accent color, in full color.

![Color Partículas](preview.gif)

There are 24 figures: a winding tunnel, times tables on a circle, the Hopf fibration, a twister, nested squares, tesseracts, a Lissajous curve, moiré circles, a Maurer rose, hyperboloids, a De Jong attractor, a twisted torus, logarithmic spirals, a cube of dots, a rosette, the superformula, vibrating strings, an envelope of circles, a Klein bottle, phyllotaxis, a harmonograph, a membrane, a wound torus and spherical harmonics.

Between each figure and the next, the particles rebuild the Omarchy wordmark letter by letter, with the whole range of colors rolling across it. Once it is built, the letters perform one after another, with a different effect each time: they spin like coins, tumble, wheel, jump, zoom, burst, crumble to sand, twist, sway like jelly, turn into balls, go down the drain or split in slices. None of the twelve comes back until all have been. Every figure gets its own light, its own distortion and its own way of spreading the color at random, and leaves trails behind. The order changes every time.

## The color

- **All the colors of the theme.** Red, orange, yellow, green, cyan, blue, the accent, magenta and brown form a ring, with their bright versions above it. Orange, the accent and brown have no bright version in a theme, so theirs is calculated.
- **Scales in between.** The steps from one color to the next, and from a deep shade to the bright version, are mixed in OKLab, a color space where equal steps look equal.
- **Eight ways to spread it**, one at random for each figure: rings, a turning color wheel, along the threads, plasma, a logarithmic spiral, copper bars in flat steps, a kaleidoscope and a moiré of two centers.
- **A rainbow for grey themes.** Where every color of the theme is a grey, as in Vantablack or White, it generates nine evenly spaced hues, each as vivid as a display can show at its lightness. It is the same rainbow in every grey theme, darker on light ones.

## Any display, any theme

Figures are laid out from the size of each display, so they fit portrait, widescreen and ultrawide ones, at any resolution. Each display gets its own copy, in its own order. It works on dark and light themes.

Everything moves in one vertex shader, so the CPU has little to do. It starts at 60 frames a second, counts the frames that really reach the screen, and lowers the trails, the halos and the frame rate if the machine can't keep up.

## How it is made

- **A formula for each figure.** Given a particle's number and the time, it answers where that particle is. Nothing is stored or simulated from one frame to the next, so the motion is the same at any frame rate.
- **Threads.** Most figures deal the particles into threads, dozens or hundreds of them, and run them along. The lines, folds and crossings you see come from there.
- **All on the GPU.** Each particle is a tiny square in a mesh, and the vertex shader places it. The CPU only passes on the time, the colors and the size of the display.
- **Trails.** Each dot stretches the way it is flying, and up to six echoes redraw the figure as it was a moment ago, the oldest the faintest.
- **Light.** One of six lights at random for each scene, with halos and star glints around whatever it touches. On dark themes light adds up where paths cross.
- **The wordmark.** `letters.png` is not a picture of the word but a table: the color of each pixel encodes the point where one particle belongs.
- **Chance.** One random number, drawn at the start, decides the order of the figures and the effects and colors of each.

The idea and the direction are nadalbatle's; the code was written with [Claude Code](https://claude.com/claude-code).

## Install as your screensaver (recommended)

This makes it the screensaver Omarchy shows when the computer is idle, and shows it right away:

```bash
omarchy screensaver install https://github.com/nadalbatle/omarchy-color-particulas-screensaver
```

It is then under Appearance > Screensaver with the others. To remove it:

```bash
omarchy screensaver remove color-particulas
```

## Install as a shell plugin

The plugin only shows the particles when you ask. It does not change your idle screensaver, and it writes no configuration of its own.

```bash
omarchy plugin add https://github.com/nadalbatle/omarchy-color-particulas-screensaver --enable
omarchy-shell shell summon io.github.nadalbatle.color-particulas '{}'
```

Any key, click, scroll or mouse movement dismisses it. To remove it:

```bash
omarchy plugin remove io.github.nadalbatle.color-particulas
```

## Dependencies

None beyond Omarchy itself. It makes no network requests. The plugin runs one command, `omarchy-theme-color --all`, to read the current theme's colors.

## Changing it

- The figures are in `figure()` in `particles.vert`, one branch each; the distortions are in `bend()`, the lights in `glow()` and the twelve letter effects in `perform()`.
- The ways of spreading the color are in `paint()`, also in `particles.vert`; the rainbow for grey themes is in `rainbow()` in `Screensaver.qml`.
- `Screensaver.qml` loads the compiled `.qsb` files, so run `./build-shaders.sh` after editing a shader.

## Compiled shaders

`particles.vert.qsb` and `particles.frag.qsb` are compiled from the two sources beside them with `qsb 6.12.1`, from Arch's `qt6-shadertools 6.12.1-1`. To check that they match, byte for byte:

```bash
./build-shaders.sh --check
```

GitHub runs the same check on every push, in a clean Arch Linux container with that version of `qsb`, and fails if a single byte differs. The results for each commit are under [Actions](https://github.com/nadalbatle/omarchy-color-particulas-screensaver/actions/workflows/shaders.yml).

Another version of `qsb` may produce different bytes from the same source. The script is only for development; neither the screensaver nor the plugin runs it.

## License

[MIT](LICENSE). The wordmark's shape comes from the logo that ships with Omarchy. This is a community project, not an official Omarchy one.
