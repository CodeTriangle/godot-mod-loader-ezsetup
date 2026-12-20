This repository is a fork of the
[original Godot Mod Loader project](https://github.com/GodotModding/godot-mod-loader)
with an extra utility
to make it easier and more possible
to set up a modded environment.

## For users

If you have been linked to this documentation,
you probably just want to set up the mod loader
on your own computer.
To do this you must:

1. Go to the [releases page](https://github.com/CodeTriangle/godot-mod-loader-ezsetup/releases)
1. Download the zip for the version your game specifies
1. Unpack this zip into your game folder.
   * This should be done such that `override.cfg`
     is in the same directory as the game's executable.

Then, install whatever mods you want
into a `mods` folder in your game directory.
This should work for most games.

## For mod creators

If you have been linked to this documentation,
you probably want to distribute the mod loader
to users of your mod.
We need to talk a little bit about
whether you're in the right place.

1. **If your game has official modding support**
   then you are not in the right place.
   Your game should have documentation
   on how to develop mods for it.
2. **If your game has no official modding support
   but a modding community with existing mods**
   then you *could* be in the right place.
   Make sure that the others in your community
   are using this page as official documentation.
3. **If your game has no modding support and no modding community**
   then you *may* be in the right place.
   If your game is written in Godot 3.x
   or Godot 4.1 through 4.4,
   you should try
   [the official Godot Mod Loader self-setup processes](https://wiki.godotmodding.com/guides/integration/mod_loader_self_setup/)
   before resorting to this one.
4. **If your game has no modding support,
   no modding community,
   and the self-setup does not work**
   then you are in the right place.
   Let's talk shop.

### What we are doing here

GML-ezsetup is an alternative
self-service installation method
for Godot Mod Loader
on versions of Godot
where GML's traditional self-setup methods
do not work.
To our knowledge, that includes
Godot 4.5 and above.
It is highly portable,
able to be downloaded and used
with no setup other than unzipping.
It is also easily redistributable,
able to be adapted
to any individual game's needs.

### The generic install

The generic install is what is offered
on the [releases page](https://github.com/CodeTriangle/godot-mod-loader-ezsetup/releases/tag/7.0.1-0)
of this project.
It contains the following files:

* `modloader.pck`: A PCK file containing all of the Godot Mod Loader code.
* `mod_boot.gd`: A small script that loads `modloader.pck`,
  making GML available to the game to load.
* `override.cfg`: A file that contains parameters
  to override certain settings
  in `project.godot`.
  It applies the autoloads in the following order:
  * `ModBoot`: Loads the modloader.
  * `ModLoaderStore`: A required autoload for GML.
  * `ModLoader`: The other required autoload for GML.
* `godot-mod-loader.LICENSE`: The license (CC-0) for GML.

Unzipping these files
in the game's root directory (`res://`)
should be enough
to get the mod loader
to a functioning state
for most games.

This, however,
may not be sufficient
for some mods
as it does not allow
for autoload classes
to be changed.
If you need to do this,
you may need to specialize the install.

### Specialized installs

In cases where the generic install
is not powerful enough
for the mod you want to create,
you may need to create
your own version of the ezsetup files
to distribute to your users.
This is done by modifying `override.cfg`
to unset and then reset autoloads.

In your decompiled game directory,
find `project.godot`
and go to the section
beginning `[autoload]`.
For Cow, it looks as follows:

```ini
[autoload]

Global="*res://scripts/Global.gd"
SoundManager="*res://scripts/SoundManager.gd"
SteamManager="*res://scripts/SteamManager.gd"
```

Then, open `override.cfg`.
For each autoload
in the game's `project.godot`,
set it to null
before GML's autoloads
and then reset it after.
The final autoload section
in `project.godot`
should look like this:

```ini
[autoload]

# unset all autoloads
Global=null
SoundManager=null
SteamManager=null

# set up mod loader autoloads
ModBoot="*res://mod_boot.gd"
ModLoaderStore="*res://addons/mod_loader/mod_loader_store.gd"
ModLoader="*res://addons/mod_loader/mod_loader.gd"

# reset all autoloads
Global="*res://scripts/Global.gd"
SoundManager="*res://scripts/SoundManager.gd"
SteamManager="*res://scripts/SteamManager.gd"
```

This should allow you
to properly override all autoloads.

#### Distributing your specialized install

In many cases,
such as the Archipelago mods
for which this project was created,
there may only be one
notable mod for your game
(that being yours).
If this is the case,
it is probably most efficient
to just distribute the ezsetup files
with your own mod,
simply zipping the ezsetup files
and your mod (in the `mods` folder)
and distributing them.

If you are aiming to create
a more robust modding scene
for your game,
you may instead want to vendor
GML-ezsetup in your own repo,
possibly forking this one.

### Building

Run the following:

```sh
# build the modloader pck
godot --headless --export-pack GML ezsetup/dist/modloader.pck
# create the zip file to distribute
godot --headless --script ezsetup/build.gd
```

You probably don't have to do this
unless you are developing
on ezsetup specifically.

## ModTool

The mainstream [Godot Mod Tool](https://github.com/GodotModding/godot-mod-tool)
will work just fine for many cases;
however, the [CodeTriangle fork](https://github.com/CodeTriangle/godot-mod-tool)
allows you to use `class_name` declarations
when running with GML-ezsetup
by exporting a global class list file
with your mod zip.
Check out the Tags section
for your game's Godot version
and use the download ZIP link.

## Troubleshooting

If you cannot get GML to work with your game,
there are a few known issues.

### Zips not supported

If you are receiving an error
that looks like:

```
Parse Error: Identifier "ZIPPacker" not declared in the current scope.
```

then it is possible that the game creator
has removed ZIP file support
from the engine
(usually to [optimize distributable size](https://docs.godotengine.org/en/stable/engine_details/development/compiling/optimizing_for_size.html))
In this case,
the easiest solution
is to make your own build
of `modloader.pck`
that includes your mod files directly
since although ZIP support can be disabled,
PCK support cannot.

### ControllerIcons

The popular addon ControllerIcons
is known to throw a fit
when the mod loader autoloads
are placed before it.
Since ControllerIcons is self-contained
and it unlikely that you will ever
need to override files from it,
placing the GML autoloads
after ControllerIcons
when reinitializing the autoloads
should fix this issue.

## Credits

This method was pioneered by [Jeffdev](https://github.com/robotzurg)
for the [Funi Raccoon Game mod for Archipelago](https://github.com/Jeffdev-Archipelago-Implementations/FuniRaccoonAP)
and further refined by [CodeTriangle](https://github.com/CodeTriangle)
for the [Cow mod for Archipelago](https://github.com/CodeTriangle/ArCowPelago).
This readme is the work of CodeTriangle.
