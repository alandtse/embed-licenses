cmake_minimum_required(VERSION 3.22)
project(EmbedLicenses VERSION 0.2.1 LANGUAGES NONE)

add_library(EmbedLicenses INTERFACE)
add_library(EmbedLicenses::EmbedLicenses ALIAS EmbedLicenses)
target_include_directories(EmbedLicenses INTERFACE "${CMAKE_CURRENT_SOURCE_DIR}/include")

include(cmake/EmbedLicenses.cmake)
