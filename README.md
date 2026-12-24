# Ogmo Editor 3 Community Edition Releases

**New releases are available on this fork of Ogmo Editor 3 Community Edition.** The latest release is [3.4.4](https://github.com/D0NM/OgmoEditor3-CE/releases/tag/3.4.4), released December 24, 2026. Visit [Ogmo Editor 3 Community Edition Releases on GitHub](https://github.com/D0NM/OgmoEditor3-CE/releases) to view and download all releases.

<p align="center">
  <img src="assets/gfx/logo.png" alt="Ogmo Editor 3" width="600">
</p>

### Open Source 2D level editor written in Haxe!
For more information, check out the [Ogmo 3 homepage](https://ogmo-editor-3.github.io/). Or just go straight to the [downloads page](https://ogmoeditor.itch.io/editor)! If you need a build for 32 bit Windows, @vontoGH has graciously made them [available here](https://github.com/vontoGH/OgmoEditor3-CE/releases)!

# Getting Started

## Run the Windows release

Install the packaged Windows installer from the project's releases. The installed application does not require Node.js or Haxe.

## Build from source

Building from source requires Haxe v4.0.0 or later and Node.js v22.15.0 or later.

### Haxe
* Install [Haxe](https://haxe.org/download/)
* Run the following commands:
```
haxelib setup
haxelib install electron
haxelib install jQueryExtern
haxelib install haxe-loader
```

## Build
```
npm i
npm run build
```
This builds the App and puts it in the `bin` directory. You can then start the app by running `npm start`, or by starting electron in the directory.

## Development
Speed up development by using Webpack's dev server! Running `npm run dev` builds the app, starts a server that will watch for changes in the project, then starts electron. If changes are found, Webpack will rebuild the source and refresh the app. If there are errors, they will show up in the app's DevTools.

While running the dev server, all code that is within `#if debug` conditionals are added in.

NOTES: 
  * Changes to `App.hx` are not watched, and the app will need to manually be rebuilt if changes are made there.
  * The app will need to be rebuilt normally (`npm run build`) in order to run it again after using the dev server.

## Packaging
```
npm i
npm run dist
```
This builds the app and creates a Windows NSIS installer executable in `dist`. Node.js is needed only to build/package the app, not to install or run the resulting executable.

# Credits
 - Created by [Maddy Thorson](https://twitter.com/MaddyThorson) and [Noel Berry](https://twitter.com/noelfb)
 - Icons & Logo by [Kyle Pulver](https://twitter.com/kylepulver)
 - Ported to Haxe and extended by [Caleb Cornett](https://twitter.com/thespydog), [Will Blanton](https://twitter.com/x01010111), and [Austin East](https://twitter.com/austinweast)
 - Contributions by [Mikhail Bratus](https://github.com/D0NM) and [Thomas Goldstein](https://github.com/thomasgoldstein)

## Hubol's notes
- Haxe version I'm using is 4.2.4
- Haxelib version is 4.0.2 (Not sure of relationship between haxe-haxelib versions)