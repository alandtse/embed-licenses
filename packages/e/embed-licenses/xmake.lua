package("embed-licenses")
set_kind("library", { headeronly = true })
set_homepage("https://github.com/alandtse/embed-licenses")
set_description("Embeds the license notices of a target's dependencies and reads them back")
-- The license of the headers, the only part that ends up in a target. The rule itself is GPL-3.0-or-later.
set_license("0BSD")

-- The files come from this repository itself, so there is nothing to download or verify. xmake keeps the installed
-- rule until the version changes. The release workflow raises it.
add_versions("0.2.0", "local")

on_install("windows", function(package)
    local root = path.join(package:scriptdir(), "..", "..", "..")
    os.cp(path.join(root, "include"), package:installdir())
end)
package_end()
