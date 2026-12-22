# Christmas Tree Made Entirely of Code

A tree that runs on a little JavaScript and a lot of punctuation. The star is made of operators, the trunk shifts bits, and each blinking light is a character. Look closely at the last branch for a wish.

**[Play the interactive scene](https://luisrpavanello.github.io/christmas-tree-code/)** · [Download the offline edition](https://github.com/luisrpavanello/christmas-tree-code/releases/download/v1.0.0/christmas-tree.html) · [Set up the macOS screen saver](#macos-screen-saver)

[![Animated Christmas tree with glowing letters, falling symbols, binary pines and gifts drawn from brackets](assets/christmas.gif)](https://luisrpavanello.github.io/christmas-tree-code/)

## Play it anywhere

Open the live page or save the offline HTML file and open it in a browser. The file includes the entire scene. Use **Pause**, **Snow on/off** and **Full screen** to set the mood. Press **Esc** to leave full screen. The web edition starts paused when your device requests reduced motion.

## Add the tree to a GitHub profile

Paste this line into your profile README. It points to the GIF in the first release.

```markdown
![Christmas tree made of code](https://raw.githubusercontent.com/luisrpavanello/christmas-tree-code/v1.0.0/assets/christmas.gif)
```

## macOS screen saver

A small Swift app displays the scene across connected screens after five minutes of inactivity. Keyboard or pointer activity dismisses it. It reads the system idle time and runs locally, without recording input or sending data.

The app uses a per-user LaunchAgent and WebKit windows. It does not lock the computer or change sleep, password or screen saver settings. An earlier system lock or display sleep can prevent the animation from appearing.

Download the [macOS source kit](https://github.com/luisrpavanello/christmas-tree-code/releases/download/v1.0.0/christmas-tree-macos.zip) and unzip it, or clone this repository. Open Terminal in the extracted folder or repository root. You need the Xcode Command Line Tools to compile the app locally. Run `xcode-select --install` if needed.

**Preview for four seconds** without installing anything at login.

```sh
bash macos/build.sh
build/Tree.app/Contents/MacOS/Tree --test
```

**Install for your account** and start automatically at login.

```sh
bash macos/install.sh
```

**Stop and uninstall** from the same directory.

```sh
bash macos/uninstall.sh
```

The installer puts the app in `~/Library/Application Support/ChristmasTreeCode/` and registers `~/Library/LaunchAgents/io.github.luisrpavanello.ChristmasTreeCode.plist`. No administrator privileges are required.

## Make your own scene

Edit the branches, colors and symbols in [src/scene.py](src/scene.py). The GIF renderer and the web animation share the same layout. The [canvas animation](src/animation.js) controls the timing and glow. The [HTML template](src/template.html) holds the controls and styles.

From the repository root, rebuild the standalone page with Python 3.

```sh
python3 src/build.py
```

Open `docs/index.html` to preview it. Rebuild the app to pick up the new scene.

To render the 48-frame GIF, use Python 3.14 and Pillow.

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python src/render.py
```

The renderer uses Menlo Bold on macOS. On other systems, set `TREE_FONT` to the path of a bold monospace TTF with math symbols. The resulting file is `assets/christmas.gif`.

Created by [Luis Renan Pavanello](https://github.com/luisrpavanello).
