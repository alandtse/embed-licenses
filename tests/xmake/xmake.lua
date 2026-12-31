set_languages("c++20")
add_repositories("embed-licenses ../..")
-- Neither installs its license text: rapidcsv comes as source, directxtk usually as a prebuilt archive.
add_requires("embed-licenses", "rapidcsv v8.92", "directxtk 24.2.0")

option("missing")
set_default(false)
option_end()

target("reader")
set_kind("binary")
add_files("../main.cpp")
add_packages("embed-licenses", "rapidcsv", "directxtk")
add_rules("@embed-licenses/embed", { bundled = has_config("missing") and "../bundled/*" or "../bundled/goo*" })
add_tests("embedded", {
    runargs = {
        "Docs/reader/THIRD-PARTY-NOTICES.txt",
        "good: COPYING.txt",
        "good: LICENSE-other.txt",
        "good-copyright: COPYRIGHT",
        "rapidcsv v8.92",
        "directxtk 24.2.0",
    },
})
target_end()

target("custom")
set_kind("binary")
add_files("../main.cpp")
add_packages("embed-licenses", "rapidcsv")
add_rules("@embed-licenses/embed", { output = "licenses/custom.txt" })
add_tests("output", { runargs = { "licenses/custom.txt", "rapidcsv v8.92" } })
target_end()
