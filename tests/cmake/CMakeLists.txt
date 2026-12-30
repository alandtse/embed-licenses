cmake_minimum_required(VERSION 3.22)
project(NoticesTest LANGUAGES CXX RC)
set(CMAKE_CXX_STANDARD 20)
set(VCPKG_INSTALLED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/../vcpkg")
set(VCPKG_TARGET_TRIPLET x64-windows)

add_subdirectory(../.. notices)
add_executable(reader ../main.cpp)
if(MISSING STREQUAL "folder")
    target_embed_licenses(reader BUNDLED ../bundled/* EXCLUDE testlib)
elseif(MISSING STREQUAL "package")
    target_embed_licenses(reader)
else()
    target_embed_licenses(reader BUNDLED ../bundled/goo* EXCLUDE testlib)
endif()

enable_testing()
add_test(NAME embedded COMMAND reader "${CMAKE_BINARY_DIR}/THIRD-PARTY-NOTICES.txt"
    "fake 1.2.3 (MIT)" "good: COPYING.txt" "good: LICENSE-other.txt")
foreach(missing folder package)
    add_test(NAME missing-${missing} COMMAND "${CMAKE_COMMAND}" -S "${CMAKE_CURRENT_SOURCE_DIR}"
        -B "${CMAKE_BINARY_DIR}/missing-${missing}" -G "${CMAKE_GENERATOR}" -DMISSING=${missing})
    set_tests_properties(missing-${missing} PROPERTIES PASS_REGULAR_EXPRESSION "has no license notice")
endforeach()
