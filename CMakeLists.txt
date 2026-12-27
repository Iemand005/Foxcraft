cmake_minimum_required(VERSION 3.15)
cmake_policy(SET CMP0091 NEW)
project(Foxcraft)

include("${CMAKE_CURRENT_SOURCE_DIR}/../FenixEngine/cmake/FenixGame.cmake")

fenix_find_engine()
fenix_collect_imgui_sources(IMGUI_SOURCE_FILES)

fenix_add_game_target(Foxcraft
  ANDROID_MAIN
  WIN32_EXE
  SOURCES main.cpp
  IMGUI_SOURCES ${IMGUI_SOURCE_FILES}
)
set(FOXCRAFT_TARGET Foxcraft)

fenix_configure_game_target(${FOXCRAFT_TARGET}
  PCH
  PIPEWIRE_X11
  VULKAN_DEFINE
)

fenix_copy_resources_post_build(${FOXCRAFT_TARGET})
# fenix_compile_shaders(${FOXCRAFT_TARGET} DEFINES -DFE_VULKAN)

fenix_setup_emscripten(${FOXCRAFT_TARGET}
  RESOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/resources"
)

if(EMSCRIPTEN AND CMAKE_BUILD_TYPE STREQUAL "Release")
  set(FOXCRAFT_PAGES_DIR ${CMAKE_CURRENT_SOURCE_DIR}/../FenixWeb/docs/FoxCraft)
  set(FOXCRAFT_OUT_DIR $<TARGET_FILE_DIR:Foxcraft>)
  add_custom_command(TARGET Foxcraft POST_BUILD
    COMMAND ${CMAKE_COMMAND} -E copy ${FOXCRAFT_OUT_DIR}/Foxcraft.wasm ${FOXCRAFT_PAGES_DIR}/Foxcraft.wasm
    COMMAND ${CMAKE_COMMAND} -E copy ${FOXCRAFT_OUT_DIR}/Foxcraft.js ${FOXCRAFT_PAGES_DIR}/Foxcraft.js
    COMMAND ${CMAKE_COMMAND} -E copy ${FOXCRAFT_OUT_DIR}/Foxcraft.data ${FOXCRAFT_PAGES_DIR}/Foxcraft.data
    COMMENT "Publishing Foxcraft build artifacts to ${FOXCRAFT_PAGES_DIR} (Release only)"
  )
endif()
