# embed-licenses

Collects the license notices of everything built into a Windows DLL or EXE, embeds them in the file and writes
`THIRD-PARTY-NOTICES.txt` for the download. Works with CMake + vcpkg and with xmake. Made for Skyrim and Fallout plugins,
but nothing in it needs a game.

- Uses the real license texts, with their copyright lines, not templates.
- Stops the build when a dependency has no license, so a new one can't be forgotten.

It does not check whether licenses are compatible with each other.

## CMake

```cmake
include(FetchContent)
FetchContent_Declare(EmbedLicenses GIT_REPOSITORY https://github.com/alandtse/embed-licenses.git GIT_TAG v0.2.1)
FetchContent_MakeAvailable(EmbedLicenses)

target_embed_licenses(MyPlugin BUNDLED extern/* EXCLUDE catch2)
```

Every installed vcpkg package is included. `EXCLUDE` the ones that don't end up in the plugin. `BUNDLED` lists submodules
and vendored folders.

## xmake

```lua
add_repositories("embed-licenses https://github.com/alandtse/embed-licenses.git v0.2.1")
add_requires("embed-licenses")

target("MyPlugin")
    add_packages("embed-licenses")
    add_rules("@embed-licenses/embed", {bundled = {"extern/*"}, exclude = {"some-package"}})
```

The packages of the target and its deps are included. xmake packages rarely keep their license text, so the first
configure downloads the pinned source of those that don't and caches the license files.

## Where the file goes

By default `Docs/<target>/THIRD-PARTY-NOTICES.txt`, in the build folder with CMake and next to the plugin with xmake. Copy
the `Docs` folder into the download as it is: mods deploy into one shared `Data` folder, so a file at the top of the
download would overwrite the one from another mod.

To change it, pass `OUTPUT <file>` in CMake or `output = "<file>"` in xmake. A relative path starts from the same folder.

## Reading them

```cpp
#include <EmbedLicenses/Notices.h>

for (const auto& notice : EmbedLicenses::Read()) { /* title, link, text */ }
```

With [SKSE Menu Framework](https://github.com/alandtse/SKSE-Menu-Framework-3), this adds a Licenses page to your section:

```cpp
#include <SKSEMenuFramework.h>
#include <EmbedLicenses/MenuPage.h>

SKSEMenuFramework::SetSection("My Plugin");
EmbedLicenses::AddMenuPage({ "Made by me.", "Source: https://github.com/me/my-plugin" });
```

## Tests

```
cmake -S tests/cmake -B build/cmake && cmake --build build/cmake --config Release && ctest --test-dir build/cmake -C Release
cd tests/xmake && xmake f -y -p windows -a x64 && xmake && xmake test
```

xmake keeps the installed rule until the package version changes. After editing it, run `xmake require --uninstall embed-licenses`.

Run `pre-commit install` once to format the code on every commit.

## License

Copyright (c) 2026 alandtse

- The build scripts and everything else: GPL-3.0-or-later, see [COPYING](COPYING). They don't affect your plugin's license.
- The headers in `include/`, which are compiled into your plugin: 0BSD, see [LICENSE](include/EmbedLicenses/LICENSE). No
  attribution needed.
