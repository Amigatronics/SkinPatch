# SkinPatch

**MorphOS-style window skins for AmigaOS 3.x**

SkinPatch changes the look of the windows on the Workbench screen in the style of MorphOS skins. It comes with two skins: **Ofour**, an AmigaOS 4 styled skin by Oliver Hummel converted to work on AmigaOS 3.x, and **OfourBlack**, a dark version of it.

- **Version:** 1.7
- **Requires:** AmigaOS 3.0+, any 68000+ CPU
- **Download:** [GitHub Releases](https://github.com/Amigatronics/SkinPatch/releases) · [Aminet (util/wb)](https://aminet.net/package/util/wb/SkinPatch) · [Hangar](https://hangar.freemem.space)

## What gets skinned

- Window gadgets: close, depth, zoom, iconify, screen depth, size, scroll arrows (AmigaOS 4 style boxed arrows)
- The title bar: gradient background and centred title
- The window frames (left, right and bottom), with adjustable width
- The scroll bars of Workbench windows and of programs that use standard BOOPSI scrollers: knob and track drawn with the skin
- The fill gauge of disk windows (AmigaOS 4 style)

## Features

- **SkinPrefs:** preferences editor with preview, skin selection, title bar height (automatic or 11-32), frame width, "all screens" and "enabled"
- Workbench window scroll arrows placed as in AmigaOS 4: square, above and to the left of the size gadget
- Skins are drawn by code from a text file with their colours (`skin.recipe`, easy to edit); skins made of IFF ILBM images still work
- Real colour gradients on 15 bit or deeper RTG screens
- Works on native (OCS/ECS/AGA) and RTG screens
- Works with the Workbench and with Directory Opus listers
- Changes are applied live from SkinPrefs, also to open drawers (AmigaOS 3.5 or newer)
- Small: SkinPatch is about 70 KB, SkinPrefs about 30 KB
- Installer script included; adds SkinPatch to `S:User-Startup`
- SkinPrefs and installer in 9 languages (EN, ES, DE, IT, FR, PL, CA, EU, GL)
- `Tools/mos2skin.py`: Python 3 converter for MorphOS skins (runs on PC)
- Full source code (68000 assembly)

## How it works

SkinPatch is a skin engine of its own, not a MorphOS skin interpreter: MorphOS skins have to be converted first.

1. When it starts, it reads the recipe of the skin (its colours) and mixes the gradients.
2. The first time a size is needed (a title bar height, a frame width, an arrow) it draws that piece once and keeps it in memory.
3. When the system draws a window gadget, SkinPatch copies its own piece instead. Title bars and frames are painted the same way.

To make your own colours, copy the drawer of a skin with another name, edit its `skin.recipe` in any text editor and choose it in SkinPrefs. The keys are explained in [ReadMe.txt](Docs/ReadMe.txt).

## Installation

Unpack the archive and double-click **Install**. Read `ReadMe.txt` for details and Shell options. When updating, reboot after installing.

## Notes

SkinPatch patches `sysiclass`, `propgclass`, `SetWindowTitles`, `CloseWindow` and `(New)ModifyProp`. If other programs (VisualPrefs, MCP, TitleShadow...) patch the same functions after it, SkinPatch cannot be stopped safely and stays active until you reboot.

Tested on AmigaOS 3.2.3 under WinUAE and on a real Amiga with CaffeineOS and PiStorm.

## History

**1.7**
- The disk fill gauge no longer flickers: every pixel is drawn only once
- The top corners of the frame are closed: the outline was missing where the title bar meets the side frames
- Window titles use the screen font, like Intuition, so they no longer change font for a moment when you press a gadget
- Titles are drawn off screen and copied in one go, so they no longer flicker
- The extra title bar gadgets of MUI windows get the skin: the window menu gadget keeps its own image and the others show their MUI symbol in the style of the skin
- Text gadgets drawn as images in the title bar of some programs get the skin bar
- The size gadget fills the right border when the border is wider than the arrows (thin frames, IControl "square proportional look"), and the vertical scroll bar is centred in the border
- Fixed: changing the IControl appearance settings while SkinPatch was running could crash the system
- Fixed: some memory was not freed when quitting SkinPatch

**1.6**
- New drawing engine: title bar, gadgets, frames, scroll arrows and scroll bars are now drawn by code from a short text file with the colours of the skin (the "recipe"), at the exact size of every window. No more light boxes or dotted lines around the gadgets
- Real colour gradients on 15 bit or deeper RTG screens; on native and 256 colour screens the nearest pens are used
- Changing the title bar height or the frame width now takes effect at once on open drawers: Workbench closes them and opens them again in the same place (AmigaOS 3.5 or newer)
- The frame width also sets the right and bottom borders, with their arrows and size gadget
- Title bar gadgets change when you press them
- The iconify gadget of consoles and other programs gets the skin, and the window menu gadget of MUI windows has an image of its own
- SkinPrefs draws its preview with the same engine
- Less work for the system: the standard gadget images are no longer drawn under the skin, and frames are copied in whole strips
- Fixed: gadgets out of line in windows of some programs
- Fixed: the installer showed parts of its first pages empty
- Fixed: title drawn twice in windows with a separate inner area (GimmeZeroZero)
- Safer when the Workbench changes between RTG and native modes

**1.5**
- AmigaOS 4 style border gadgets: the scroll arrows sit in small boxes and the size gadget is an outlined triangle; on Workbench windows the arrows are placed as in AmigaOS 4 (square, above and to the left of the size gadget) and the right and bottom frames have the same width
- The title bar height chosen in SkinPrefs now really sets the height of the title bars of new windows (11 to 32), with the gadgets at full height, whatever the Workbench font
- AmigaOS 4 style disk fill gauge: light grey tube with tick marks
- Fixed: after resizing a window on an RTG screen, a dotted pattern could stay over the scroll arrows or the title bar gadgets
- OfourBlack: the gadgets of inactive windows are light grey, like their frames

**1.4**
- The Workbench font or screen mode can be changed again while SkinPatch is running (the screen was kept locked); SkinPatch follows the new Workbench screen by itself
- The disk fill gauge uses a shade of the skin colours instead of black (darker on light skins, lighter on dark skins)
- "Check for updates" understands versions like 1.4.1

**1.3**
- SkinPrefs and installer in 9 languages, with short guides in each language
- "Check for updates" button in SkinPrefs (needs TCP/IP)
- Fill gauge of disk windows drawn with the skin
- Works with Directory Opus: its listers get the skin too (iconify gadget and scroll bars)

**1.2**
- Iconify gadget of AmigaOS 3.2.3 windows skinned
- Workbench scroll bars given back at once when SkinPatch is turned off in SkinPrefs
- SkinPrefs shows the SkinPatch logo

**1.1**
- "Enabled" switch in SkinPrefs
- Iconify gadget and program scroll bars skinned
- OfourBlack dark skin; title text colour follows the title bar
- Gaps around the scroll arrows filled with the window frame
- Faster repainting while windows are moved or resized
- New icons

**1.0**
- First release

## Credits

SkinPatch and SkinPrefs by **Isra Ortuño (Gogeta) - Amigatronics**.
Written in 68000 assembly with the help of Claude (Anthropic AI).

[amigatronics.com](https://amigatronics.com) · [en.amigatronics.com](https://en.amigatronics.com) · amigatronics@amigatronics.com

Beta testing: **Oscar Raventos**, **Soy** and **Miguel Ángel C**. Thanks also to **Amiga Factory** for trying it out.

Ofour skin (C) 2005 Oliver Hummel. Freely redistributable Mailware: if you like it, send him a mail. Original ReadMe included. OfourBlack is a recoloured version of Ofour; all credit for the artwork goes to Oliver Hummel.

AmigaOS is a trademark of Hyperion Entertainment. MorphOS is a trademark of the MorphOS Team.

## License

SkinPatch and SkinPrefs are released under the [MIT License](LICENSE). The Ofour and OfourBlack skins keep their own terms (see above).

<a href="https://ko-fi.com/amigatronics"><img src="https://amigatronics.com/wp-content/uploads/2026/12/kofi-buy-us-a-coffee.png" alt="Buy us a coffee at ko-fi.com" height="36"></a>
