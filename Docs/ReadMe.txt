SkinPatch 1.7 - window skins for AmigaOS 3.x
============================================

Made by Isra Ortuño (Gogeta) - Amigatronics
https://amigatronics.com  /  https://en.amigatronics.com
amigatronics@amigatronics.com

Written in 68000 assembly with the help of Claude (Anthropic AI).
MorphOS skins are converted to IFF with a Python tool.


What it does
------------
SkinPatch changes the look of the windows on the Workbench screen, in
the style of MorphOS skins:

  - window gadgets: close, depth, zoom, iconify, screen depth, size and
    the scroll arrows
  - the title bar (gradient background and centred title)
  - the window frames (left, right and bottom)
  - the fill gauge of disk windows (left border)
  - the scroll bars of Workbench windows and of programs that use
    standard BOOPSI scrollers (knob and track drawn with the skin)

Two skins are included:

  Ofour       an AmigaOS 4 styled skin made for MorphOS by Oliver
              Hummel (see "Credits")
  OfourBlack  a dark version of Ofour: black title bar and frames on
              the active window, inactive windows as in Ofour


What's new in 1.7
-----------------
  - the disk fill gauge no longer flickers: every pixel is drawn only
    once
  - the top corners of the frame are closed: the outline was missing
    where the title bar meets the side frames
  - window titles use the screen font, like Intuition, so they no longer
    change font for a moment when you press a gadget
  - titles are drawn off screen and copied in one go, so they no longer
    flicker
  - the extra title bar gadgets of MUI windows get the skin: the window
    menu gadget keeps its own image and the others show their MUI symbol
    in the style of the skin
  - text gadgets drawn as images in the title bar of some programs get
    the skin bar
  - the size gadget fills the right border when the border is wider
    than the arrows (thin frames, IControl "square proportional look"),
    and the vertical scroll bar is centred in the border
  - fixed: changing the IControl appearance settings while SkinPatch was
    running could crash the system
  - fixed: some memory was not freed when quitting SkinPatch


What's new in 1.6
-----------------
  - new drawing engine: title bar, gadgets, frames, scroll arrows and
    scroll bars are now drawn by code from a short text file with the
    colours of the skin (the "recipe"), at the exact size of every
    window. No more light boxes or dotted lines around the gadgets
  - real colour gradients on 15 bit or deeper RTG screens; on native and
    256 colour screens the nearest pens are used
  - changing the title bar height or the frame width now takes effect at
    once on open drawers: Workbench closes them and opens them again in
    the same place (AmigaOS 3.5 or newer)
  - the frame width also sets the right and bottom borders, with their
    arrows and size gadget
  - title bar gadgets change when you press them
  - the iconify gadget of consoles and other programs gets the skin, and
    the window menu gadget of MUI windows has an image of its own
  - SkinPrefs draws its preview with the same engine
  - less work for the system: the standard gadget images are no longer
    drawn under the skin, and frames are copied in whole strips
  - fixed: gadgets out of line in windows of some programs
  - fixed: the installer showed parts of its first pages empty
  - fixed: title drawn twice in windows with a separate inner area
    (GimmeZeroZero)
  - safer when the Workbench changes between RTG and native modes


What's new in 1.5
-----------------
  - AmigaOS 4 style border gadgets: the scroll arrows sit in small
    boxes and the size gadget is an outlined triangle; on Workbench
    windows the arrows are placed as in AmigaOS 4 (square, above and to
    the left of the size gadget) and the right and bottom frames have
    the same width
  - the title bar height chosen in SkinPrefs now really sets the height
    of the title bars of new windows (11 to 32), with the gadgets at
    full height, whatever the Workbench font
  - AmigaOS 4 style disk fill gauge: light grey tube with tick marks
  - fixed: after resizing a window on an RTG screen, a dotted pattern
    could stay over the scroll arrows or the title bar gadgets
  - OfourBlack: the gadgets of inactive windows are light grey, like
    their frames


What's new in 1.4
-----------------
  - the Workbench font or screen mode can be changed again while
    SkinPatch is running (the screen was kept locked); SkinPatch
    follows the new Workbench screen by itself
  - the disk fill gauge uses a shade of the skin colours instead of
    black (darker on light skins, lighter on dark skins)
  - "Check for updates" understands versions like 1.4.1


What's new in 1.3
-----------------
  - SkinPrefs and the installer in 9 languages: English, Español,
    Deutsch, Italiano, Français, Polski, Català, Euskara and Galego
    (short guides in each language in the Docs drawer)
  - "Check for updates" button in SkinPrefs (looks at Aminet)
  - the fill gauge of disk windows is drawn with the skin
  - works with Directory Opus: its listers get the skin too, including
    the iconify gadget and the scroll bars


What's new in 1.2
-----------------
  - the iconify gadget of AmigaOS 3.2.3 windows is skinned too
  - turning SkinPatch off in SkinPrefs gives the Workbench scroll bars
    back to the system at once (they were left blank until the window
    was closed)
  - SkinPrefs shows the SkinPatch logo


What's new in 1.1
-----------------
  - "Enabled" switch in SkinPrefs: turn the skins off without
    uninstalling
  - the iconify gadget of title bars is skinned
  - scroll bars of programs (BOOPSI propgclass) are skinned too, also
    after moving or resizing the window
  - new dark skin OfourBlack; the title text is drawn white or black
    depending on the brightness of the title bar
  - gaps around the scroll arrows and the size gadget are filled with
    the window frame
  - faster repainting while windows are moved or resized
  - new icons


How it works
------------
SkinPatch is a skin engine of its own. It does not read or run MorphOS
skins: it can only use them after they are converted (see "Skins").

  1. When it starts, SkinPatch reads the recipe of the skin and mixes its
     gradients.
  2. The first time a size is needed (a title bar height, a frame width,
     an arrow) it draws that piece once and keeps it in memory.
  3. When the system draws a window gadget, SkinPatch copies its own
     piece instead. Title bars and frames are painted the same way.

Only the colours are stored, so every height looks sharp. Skins without
a recipe still work with their IFF images, as in 1.5.


Requirements
------------
  - AmigaOS 3.0 or newer (tested on AmigaOS 3.2.3 in WinUAE and
    on a real Amiga with CaffeineOS and PiStorm)
  - any 68000 or better CPU
  - works on native and RTG (graphics card) screens
  - works with the Workbench and with Directory Opus listers


Installation
------------
Double-click "Install" and choose your language. It copies:

  SkinPatch   to C:
  SkinPrefs   to SYS:Prefs
  Skins       to SYS:Prefs/Skins
  Catalogs    to LOCALE:Catalogs (translations of SkinPrefs)

and adds "Run >NIL: C:SkinPatch" to S:User-Startup. The first time it
also installs default settings (Ofour skin, automatic height,
8 pixel frames).

If you are updating, reboot after installing: a running SkinPatch
cannot always be stopped (see "Notes").


SkinPrefs
---------
Open SYS:Prefs/SkinPrefs to choose:

  Skins             the skin to use, with a preview
  Title bar height  "Automatic" uses the height of your Workbench title
                    bar; a number makes the title bars that tall (11 to
                    32), whatever the screen font
  Enabled           uncheck it to turn SkinPatch off
  All screens       skin windows on every screen, not only Workbench
  Frame             width of the window frames (default 8 pixels)
  Check for updates asks Aminet for the latest version; needs an
                    Internet connection and a running TCP/IP stack
                    (Roadshow, Miami, AmiTCP...)

  Save    keep the settings (ENVARC:) and apply them
  Use     apply them until the next reboot
  Test    apply them and keep the window open
  Cancel  go back to the previous settings

When the height or the frame changes, open drawers are closed and opened
again in the same place (this needs AmigaOS 3.5 or newer). Windows of
programs keep their size until you close and open them.

SkinPrefs uses the language chosen in the installer (it is kept in
ENVARC:SkinPatch.language). Run the installer again to change it. New
translations are welcome: the catalog sources are in Source/Catalogs.


Shell usage
-----------
  SkinPatch [SKIN=<drawer>] [ALLSCREENS] [BORDER=<n>] [QUIT]

  SKIN=<drawer>  use the skin images in that drawer
  ALLSCREENS     skin windows on every screen
  BORDER=<n>     frame width in pixels (2-16), overrides SkinPrefs
  QUIT           stop the running SkinPatch (when possible)


Skins
-----
A skin is a drawer in SYS:Prefs/Skins with one sub-drawer per title bar
height (11 ... 32). Each one holds IFF ILBM images; every image has
three frames side by side: [normal][pressed][inactive window].

  close.iff depth.iff zoom.iff iconify.iff  title bar gadgets
  sdepth.iff                                 screen depth gadget
  size.iff left.iff right.iff up.iff down.iff border gadgets
  bar.iff                                    title bar background
  frameh.iff framev.iff                      window frames
  knobh.iff knobv.iff                        scroll bar knobs
  troughh.iff troughv.iff                    scroll bar tracks

Recipes: a text file called "skin.recipe" in the drawer of the skin
(next to the height sub-drawers). When it is there, SkinPatch draws the
skin from it; the images are only used for the screen depth gadget.
One "key=RRGGBB" per line, ";" starts a comment, all the keys are needed:

  bar.top bar.bottom                        title bar and frame gradient
  edge light shade                          outline, light and dark lines
  symbol symbol.back outline                gadget symbols
  knob.edge knob.top knob.bottom            scroll bar knobs and arrows
  inactive.<any of the keys above>          the same, inactive window
  pressed.close pressed.depth pressed.zoom  symbol colour when pressed
  pressed.iconify
  pressed.knob.top pressed.knob.bottom      knob and arrows when pressed

To make your own colours, copy the drawer of a skin with another name,
edit its skin.recipe in any text editor and choose it in SkinPrefs.

Converting MorphOS skins: the drawer "Tools" holds mos2skin.py, a Python
3 script (needs Pillow) that runs on a PC:

  python3 mos2skin.py <MorphOS skin drawer> <output drawer> 11 12 ... 24

Copy the output drawer to SYS:Prefs/Skins/<name>. Please respect the
licence of each skin before sharing converted skins. makedark.py, in
the same drawer, is the script that made OfourBlack from Ofour.


Notes
-----
  - SkinPatch patches the sysiclass and propgclass image/gadget
    classes, SetWindowTitles, CloseWindow and (New)ModifyProp. If other
    programs patch the same functions after it (VisualPrefs, MCP,
    TitleShadow...), SkinPatch cannot stop safely; "SkinPatch QUIT"
    will say so and it stays active until you reboot.
  - The Workbench scroll bars are drawn by SkinPatch while their window
    is open; everything is given back to Workbench when it closes.
  - While a window is being resized, a little of the system frame can
    show for a moment next to the scroll arrows.
  - After a drawer is opened again, icons without a saved position may
    move: use "Snapshot" in the Workbench menus to keep them.
  - Some systems (for example CaffeineOS) draw an extra line inside the
    window around the scroll gadgets; SkinPatch leaves it alone because
    it belongs to the window contents.


Credits
-------
SkinPatch and SkinPrefs: Isra Ortuño (Gogeta) - Amigatronics, written
in 68000 assembly with the help of Claude (Anthropic AI).
Contact: amigatronics@amigatronics.com

Beta testing: Oscar Raventos, Soy and Miguel Ángel C.
Thanks also to Amiga Factory for trying it out.

Ofour skin: (C) 2005 Oliver Hummel. An OS4 styled Intuition skin for
MorphOS, "freely redistributable. You may use it for your own skin
e.g. Visual Prefs." It is Mailware: if you like it, send him a mail.
Its original ReadMe is in SYS:Prefs/Skins/Ofour/Ofour_ReadMe.txt.
Converted to SkinPatch format; the MUI, requester and menu artwork of
the original package is not included.

OfourBlack: a recoloured version of Ofour by Isra Ortuño (Gogeta) -
Amigatronics. All credit for the original artwork goes to Oliver
Hummel.

AmigaOS is a trademark of Hyperion Entertainment. MorphOS is a
trademark of the MorphOS Team.
