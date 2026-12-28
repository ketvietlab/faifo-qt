# SPDX-License-Identifier: MPL-2.0
cmake_minimum_required(VERSION 3.21)
project(FaifoQt VERSION 0.1.0 DESCRIPTION "Faifo Design components for Qt" LANGUAGES CXX)

option(FAIFOQT_BUILD_WIDGETS "Build FaifoQt::Widgets" ON)
option(FAIFOQT_BUILD_QUICK "Build the Faifo QML module (FaifoQt::Quick)" ON)
option(FAIFOQT_BUILD_TESTS "Build FaifoQt tests" ${PROJECT_IS_TOP_LEVEL})
option(FAIFOQT_BUILD_EXAMPLES "Build the FaifoQt kitchensink" ${PROJECT_IS_TOP_LEVEL})
# An app that builds the kit with FetchContent or add_subdirectory links it statically and must
# not install its headers, archives and CMake package into the app's install tree.
option(FAIFOQT_INSTALL "Install FaifoQt as a CMake package" ${PROJECT_IS_TOP_LEVEL})

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Qt 6.8 is the oldest Qt a consumer ships (KétChat); KetPlus uses 6.11.
set(faifoqt_qt_components Core Gui Svg)
if(FAIFOQT_BUILD_WIDGETS)
    list(APPEND faifoqt_qt_components Widgets PrintSupport)
endif()
if(FAIFOQT_BUILD_QUICK)
    list(APPEND faifoqt_qt_components Qml Quick QuickControls2)
endif()
if(FAIFOQT_BUILD_TESTS)
    list(APPEND faifoqt_qt_components Test)
endif()
if(FAIFOQT_BUILD_EXAMPLES AND FAIFOQT_BUILD_WIDGETS AND FAIFOQT_BUILD_QUICK)
    list(APPEND faifoqt_qt_components QuickWidgets)
endif()
find_package(Qt6 6.8 REQUIRED COMPONENTS ${faifoqt_qt_components})
qt_standard_project_setup(REQUIRES 6.8)

function(faifoqt_warnings target)
    if(MSVC)
        target_compile_options(${target} PRIVATE /W4 /permissive-)
    else()
        target_compile_options(${target} PRIVATE -Wall -Wextra -Wpedantic)
    endif()
endfunction()

# Tokens: generated design-system values, faifo::Appearance and the shared component recipes.
add_library(faifoqt_tokens STATIC
    src/tokens/FaifoTokens.h src/tokens/FaifoTokens.cpp
    src/tokens/FaifoAppearance.h src/tokens/FaifoAppearance.cpp
    src/tokens/FaifoRecipes.h src/tokens/FaifoRecipes.cpp
    src/tokens/FaifoOverlayRecipes.cpp
    src/tokens/FaifoNavigationRecipes.cpp
    src/tokens/FaifoConversationRecipes.h src/tokens/FaifoConversationRecipes.cpp
    src/tokens/FaifoSidebarTreeRecipes.h src/tokens/FaifoSidebarTreeRecipes.cpp
    src/tokens/FaifoRichRecipes.h src/tokens/FaifoRichRecipes.cpp
    src/tokens/FaifoMarkdown.h src/tokens/FaifoMarkdown.cpp
    src/tokens/FaifoSyntax.h src/tokens/FaifoSyntax.cpp
    src/tokens/FaifoTextRecipes.h src/tokens/FaifoTextRecipes.cpp
    src/tokens/FaifoMentionTokens.h src/tokens/FaifoMentionTokens.cpp
    src/tokens/FaifoChatRecipes.h src/tokens/FaifoChatRecipes.cpp
    src/tokens/FaifoControlRecipes.h src/tokens/FaifoControlRecipes.cpp
    src/tokens/FaifoSurfaceRecipes.h src/tokens/FaifoSurfaceRecipes.cpp
    src/tokens/FaifoLightboxRecipes.h src/tokens/FaifoLightboxRecipes.cpp
    src/tokens/FaifoProfile.h src/tokens/FaifoProfile.cpp
    src/tokens/FaifoProfileDesignSystem.cpp src/tokens/FaifoProfileKetPlus.cpp
    src/tokens/FaifoSidebarTreeProfile.h src/tokens/FaifoSidebarTreeProfile.cpp
)
add_library(FaifoQt::Tokens ALIAS faifoqt_tokens)
target_include_directories(faifoqt_tokens PUBLIC
    "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src/tokens>"
    "$<INSTALL_INTERFACE:include/FaifoQt>"
)
target_link_libraries(faifoqt_tokens PUBLIC Qt6::Core Qt6::Gui)
set_target_properties(faifoqt_tokens PROPERTIES EXPORT_NAME Tokens)
faifoqt_warnings(faifoqt_tokens)

# Icons: Porto Faifo Symbols and kit SVGs (SIL OFL 1.1) compiled in, with the size and weight rules.
qt_add_resources(faifoqt_icon_resources src/icons/generated/pf-symbols.qrc)
add_library(faifoqt_icons STATIC
    src/icons/FaifoIcons.h src/icons/FaifoIcons.cpp ${faifoqt_icon_resources}
)
add_library(FaifoQt::Icons ALIAS faifoqt_icons)
target_include_directories(faifoqt_icons PUBLIC
    "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src/icons>"
    "$<INSTALL_INTERFACE:include/FaifoQt>"
)
target_link_libraries(faifoqt_icons PUBLIC Qt6::Gui PRIVATE Qt6::Svg)
set_target_properties(faifoqt_icons PROPERTIES EXPORT_NAME Icons)
faifoqt_warnings(faifoqt_icons)

if(FAIFOQT_BUILD_WIDGETS)
    add_library(faifoqt_widgets STATIC
        src/widgets/FaifoStyle.h src/widgets/FaifoStyle.cpp
        src/widgets/FaifoButton.h src/widgets/FaifoButton.cpp
        src/widgets/FaifoBadge.h src/widgets/FaifoBadge.cpp
        src/widgets/FaifoTag.h src/widgets/FaifoTag.cpp
        src/widgets/FaifoIcon.h src/widgets/FaifoIcon.cpp
        src/widgets/FaifoTextField.h src/widgets/FaifoTextField.cpp
        src/widgets/FaifoSelect.h src/widgets/FaifoSelect.cpp
        src/widgets/FaifoToggle.h src/widgets/FaifoToggle.cpp
        src/widgets/FaifoChoice.h src/widgets/FaifoChoice.cpp
        src/widgets/FaifoFieldRow.h src/widgets/FaifoFieldRow.cpp
        src/widgets/FaifoBanner.h src/widgets/FaifoBanner.cpp
        src/widgets/FaifoToast.h src/widgets/FaifoToast.cpp
        src/widgets/FaifoDialog.h src/widgets/FaifoDialog.cpp
        src/widgets/FaifoMenuPainter.h src/widgets/FaifoMenuPainter.cpp
        src/widgets/FaifoShadow.h
        src/widgets/FaifoNativeOverlay.h
        src/widgets/FaifoNavItem.h src/widgets/FaifoNavItem.cpp
        src/widgets/FaifoSegmentedControl.h src/widgets/FaifoSegmentedControl.cpp
        src/widgets/FaifoAnimationClock.h src/widgets/FaifoAnimationClock.cpp
        src/widgets/FaifoSpinnerFrames.h src/widgets/FaifoSpinnerFrames.cpp
        src/widgets/FaifoActivityIndicator.h src/widgets/FaifoActivityIndicator.cpp
        src/widgets/FaifoEmptyState.h src/widgets/FaifoEmptyState.cpp
        src/widgets/FaifoBarPainter.h src/widgets/FaifoBarPainter.cpp
        src/widgets/FaifoParagraph.h
        src/widgets/FaifoConversationRow.h src/widgets/FaifoConversationRow.cpp
        src/widgets/FaifoComposer.h src/widgets/FaifoComposer.cpp
        src/widgets/FaifoTranscript.h src/widgets/FaifoTranscript.cpp
        src/widgets/FaifoActivityRow.h src/widgets/FaifoActivityRow.cpp
        src/widgets/FaifoMarkdownView.h src/widgets/FaifoMarkdownView.cpp
        src/widgets/FaifoMentionPicker.h src/widgets/FaifoMentionPicker.cpp
        src/widgets/FaifoTextArea.h src/widgets/FaifoTextArea.cpp
        src/widgets/FaifoExpandableText.h src/widgets/FaifoExpandableText.cpp
        src/widgets/FaifoThemeCard.h src/widgets/FaifoThemeCard.cpp
        src/widgets/FaifoUpdateCard.h src/widgets/FaifoUpdateCard.cpp
        src/widgets/FaifoTaskBar.h src/widgets/FaifoTaskBar.cpp
        src/widgets/FaifoDiffView.h src/widgets/FaifoDiffView.cpp
        src/widgets/FaifoChangedFiles.h src/widgets/FaifoChangedFiles.cpp
        src/widgets/FaifoFileRow.h src/widgets/FaifoFileRow.cpp
        src/widgets/FaifoCommandPalette.h src/widgets/FaifoCommandPalette.cpp
        src/widgets/FaifoChrome.h src/widgets/FaifoChrome.cpp
        src/widgets/FaifoRouteTabs.h src/widgets/FaifoRouteTabs.cpp
        src/widgets/FaifoTreeItem.h src/widgets/FaifoTreeItem.cpp
        src/widgets/FaifoSidebarTree.h src/widgets/FaifoSidebarTreeDetail.h
        src/widgets/FaifoSidebarTreeHeaders.cpp src/widgets/FaifoSidebarTeamBranch.cpp
        src/widgets/FaifoSidebarRow.cpp
        src/widgets/FaifoAvatar.h src/widgets/FaifoAvatar.cpp
        src/widgets/FaifoStepSlider.h src/widgets/FaifoStepSlider.cpp
        src/widgets/FaifoSliderPainter.h src/widgets/FaifoSliderPainter.cpp
        src/widgets/FaifoGallery.h src/widgets/FaifoGallery.cpp
        src/widgets/FaifoActivityGroup.h src/widgets/FaifoActivityGroup.cpp
        src/widgets/FaifoQuestionCard.h src/widgets/FaifoQuestionCard.cpp
        src/widgets/FaifoSuggestion.h src/widgets/FaifoSuggestion.cpp
        src/widgets/FaifoAttachmentChip.h src/widgets/FaifoAttachmentChip.cpp
        src/widgets/FaifoMeter.h src/widgets/FaifoMeter.cpp
        src/widgets/FaifoPopover.h src/widgets/FaifoPopover.cpp
        src/widgets/FaifoHoverCard.h src/widgets/FaifoHoverCard.cpp
        src/widgets/FaifoLightboxButton.h src/widgets/FaifoLightboxButton.cpp
        src/widgets/FaifoLightboxThumb.h src/widgets/FaifoLightboxThumb.cpp
        src/widgets/FaifoLightbox.h src/widgets/FaifoLightbox.cpp src/widgets/FaifoLightboxInput.cpp
        src/widgets/FaifoPrint.h src/widgets/FaifoPrint.cpp
    )
    add_library(FaifoQt::Widgets ALIAS faifoqt_widgets)
    target_include_directories(faifoqt_widgets PUBLIC
        "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src/widgets>"
        "$<INSTALL_INTERFACE:include/FaifoQt>"
    )
    target_link_libraries(faifoqt_widgets PUBLIC FaifoQt::Tokens FaifoQt::Icons Qt6::Widgets
                                            Qt6::PrintSupport)
    set_target_properties(faifoqt_widgets PROPERTIES EXPORT_NAME Widgets)
    # libxcb reads what an X11 window shows. Qt's X11 plugin loads it as well, and its headers
    # come with the OpenGL development package that Qt Gui needs.
    get_target_property(faifoqt_gui_features Qt6::Gui QT_ENABLED_PUBLIC_FEATURES)
    if(UNIX AND NOT APPLE AND "xcb" IN_LIST faifoqt_gui_features)
        find_library(FAIFOQT_XCB_LIBRARY xcb REQUIRED)
        find_path(FAIFOQT_XCB_INCLUDE_DIR xcb/xcb.h REQUIRED)
        target_sources(faifoqt_widgets PRIVATE
            src/widgets/FaifoX11Snapshot.h src/widgets/FaifoX11Snapshot.cpp)
        target_include_directories(faifoqt_widgets PRIVATE "${FAIFOQT_XCB_INCLUDE_DIR}")
        target_compile_definitions(faifoqt_widgets PRIVATE FAIFOQT_X11)
        # By name, so that an installed kit does not carry this machine's path.
        target_link_libraries(faifoqt_widgets PRIVATE xcb)
    endif()
    faifoqt_warnings(faifoqt_widgets)
endif()

if(FAIFOQT_BUILD_QUICK)
    # Static QML module `Faifo`. A consumer links FaifoQt::Quick and FaifoQt::QuickPlugin and adds
    # Q_IMPORT_QML_PLUGIN(FaifoPlugin) once.
    qt_add_library(faifoqt_quick STATIC)
    qt_add_qml_module(faifoqt_quick
        URI Faifo
        VERSION 1.0
        PLUGIN_TARGET faifoqt_quickplugin
        OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/qml/Faifo
        CLASS_NAME FaifoPlugin
        SOURCES src/quick/FaifoTheme.h src/quick/FaifoTheme.cpp src/quick/FaifoThemeDetail.h src/quick/FaifoThemeSurfaces.cpp src/quick/FaifoThemeControls.cpp src/quick/FaifoThemeChat.cpp src/quick/FaifoThemeLightbox.cpp src/quick/FaifoThemeSidebar.cpp
                src/quick/FaifoThemeText.cpp src/quick/FaifoMentionTokensItem.h src/quick/FaifoMentionTokensItem.cpp
        QML_FILES src/quick/qml/FaifoButton.qml src/quick/qml/FaifoIconButton.qml
                  src/quick/qml/FaifoBadge.qml src/quick/qml/FaifoTag.qml src/quick/qml/FaifoIcon.qml
                  src/quick/qml/FaifoTextField.qml src/quick/qml/FaifoSelect.qml
                  src/quick/qml/FaifoToggleIndicator.qml src/quick/qml/FaifoCheckbox.qml
                  src/quick/qml/FaifoRadio.qml src/quick/qml/FaifoChoice.qml
                  src/quick/qml/FaifoFieldRow.qml src/quick/qml/FaifoShadow.qml
                  src/quick/qml/FaifoBanner.qml src/quick/qml/FaifoToast.qml
                  src/quick/qml/FaifoDialog.qml src/quick/qml/FaifoMenu.qml
                  src/quick/qml/FaifoMenuItem.qml src/quick/qml/FaifoMenuSeparator.qml
                  src/quick/qml/FaifoMenuSection.qml
                  src/quick/qml/FaifoToolTip.qml src/quick/qml/FaifoNavItem.qml
                  src/quick/qml/FaifoKbd.qml src/quick/qml/FaifoSegmentedControl.qml
                  src/quick/qml/FaifoTabBar.qml src/quick/qml/FaifoTabButton.qml
                  src/quick/qml/FaifoProgressBar.qml src/quick/qml/FaifoActivityIndicator.qml
                  src/quick/qml/FaifoEmptyState.qml src/quick/qml/FaifoConversationRow.qml
                  src/quick/qml/FaifoComposer.qml src/quick/qml/FaifoReadingText.qml
                  src/quick/qml/FaifoUserMessage.qml src/quick/qml/FaifoAssistantMessage.qml
                  src/quick/qml/FaifoDayDivider.qml src/quick/qml/FaifoActivityRow.qml
                  src/quick/qml/FaifoMarkdownText.qml src/quick/qml/FaifoCodeBlock.qml
                  src/quick/qml/FaifoMarkdown.qml src/quick/qml/FaifoMentionPicker.qml
                  src/quick/qml/FaifoUsageRing.qml
                  src/quick/qml/FaifoTextArea.qml src/quick/qml/FaifoExpandableText.qml
                  src/quick/qml/FaifoCommandPalette.qml
                  src/quick/qml/FaifoCommandResult.qml
                  src/quick/qml/FaifoFileRow.qml
                  src/quick/qml/FaifoChangedFiles.qml
                  src/quick/qml/FaifoDiffView.qml
                  src/quick/qml/FaifoTaskRow.qml
                  src/quick/qml/FaifoTaskBar.qml
                  src/quick/qml/FaifoUpdateCard.qml
                  src/quick/qml/FaifoUpdatePill.qml
                  src/quick/qml/FaifoThemeCard.qml
                  src/quick/qml/FaifoAccentSwatch.qml
                  src/quick/qml/FaifoPaneHeader.qml
                  src/quick/qml/FaifoBreadcrumb.qml
                  src/quick/qml/FaifoStatusBar.qml
                  src/quick/qml/FaifoStatusItem.qml
                  src/quick/qml/FaifoRouteTabs.qml
                  src/quick/qml/FaifoGroupHeader.qml
                  src/quick/qml/FaifoTreeItem.qml
                  src/quick/qml/FaifoSidebarRepositoryHeader.qml
                  src/quick/qml/FaifoSidebarTeamBranch.qml
                  src/quick/qml/FaifoSidebarSectionLabel.qml
                  src/quick/qml/FaifoSidebarRow.qml
                  src/quick/qml/FaifoSidebarTreeGuide.qml
                  src/quick/qml/FaifoAvatar.qml
                  src/quick/qml/FaifoStepSlider.qml
                  src/quick/qml/FaifoSlider.qml
                  src/quick/qml/FaifoGallery.qml
                  src/quick/qml/FaifoActivityGroup.qml
                  src/quick/qml/FaifoQuestionCard.qml
                  src/quick/qml/FaifoSuggestion.qml
                  src/quick/qml/FaifoAttachmentChip.qml
                  src/quick/qml/FaifoMeter.qml
                  src/quick/qml/FaifoPopoverDivider.qml
                  src/quick/qml/FaifoPopoverText.qml
                  src/quick/qml/FaifoPopover.qml
                  src/quick/qml/FaifoHoverCard.qml
                  src/quick/qml/FaifoLightboxButton.qml
                  src/quick/qml/FaifoLightboxThumb.qml
                  src/quick/qml/FaifoLightbox.qml
        RESOURCE_PREFIX /qt/qml
    )
    foreach(file FaifoButton FaifoIconButton FaifoBadge FaifoTag FaifoIcon FaifoTextField FaifoSelect
                 FaifoToggleIndicator FaifoCheckbox FaifoRadio FaifoChoice FaifoFieldRow FaifoShadow
                 FaifoBanner FaifoToast FaifoDialog FaifoMenu FaifoMenuItem FaifoMenuSeparator FaifoMenuSection FaifoToolTip
                 FaifoNavItem FaifoKbd FaifoSegmentedControl FaifoTabBar FaifoTabButton FaifoProgressBar
                 FaifoActivityIndicator FaifoEmptyState FaifoConversationRow FaifoComposer
                 FaifoReadingText FaifoUserMessage FaifoAssistantMessage FaifoDayDivider FaifoActivityRow
                 FaifoMarkdownText FaifoCodeBlock FaifoMarkdown FaifoMentionPicker FaifoUsageRing FaifoCommandPalette FaifoCommandResult FaifoFileRow FaifoChangedFiles FaifoDiffView FaifoTaskRow FaifoTaskBar FaifoUpdateCard FaifoUpdatePill FaifoThemeCard FaifoAccentSwatch FaifoPaneHeader FaifoBreadcrumb FaifoStatusBar FaifoStatusItem FaifoRouteTabs FaifoGroupHeader FaifoTreeItem FaifoSidebarRepositoryHeader FaifoSidebarTeamBranch FaifoSidebarSectionLabel FaifoSidebarRow FaifoSidebarTreeGuide FaifoAvatar FaifoStepSlider FaifoSlider FaifoGallery FaifoActivityGroup FaifoQuestionCard FaifoSuggestion FaifoAttachmentChip FaifoMeter FaifoPopoverDivider FaifoPopoverText FaifoPopover FaifoHoverCard FaifoLightboxButton FaifoLightboxThumb FaifoLightbox)
        set_source_files_properties(src/quick/qml/${file}.qml PROPERTIES QT_RESOURCE_ALIAS ${file}.qml)
    endforeach()
    add_library(FaifoQt::Quick ALIAS faifoqt_quick)
    add_library(FaifoQt::QuickPlugin ALIAS faifoqt_quickplugin)
    target_include_directories(faifoqt_quick PUBLIC
        "$<BUILD_INTERFACE:${CMAKE_CURRENT_SOURCE_DIR}/src/quick>"
    )
    target_link_libraries(faifoqt_quick PUBLIC FaifoQt::Tokens FaifoQt::Icons Qt6::Qml Qt6::Quick Qt6::QuickControls2)
    faifoqt_warnings(faifoqt_quick)
endif()

if(FAIFOQT_BUILD_TESTS)
    enable_testing()
    add_subdirectory(tests)
endif()

if(FAIFOQT_BUILD_EXAMPLES AND FAIFOQT_BUILD_WIDGETS AND FAIFOQT_BUILD_QUICK)
    add_subdirectory(examples/kitchensink)
endif()

if(FAIFOQT_INSTALL)
    # Install Tokens and Widgets as a CMake package. The static QML module is consumed with
    # add_subdirectory for now (docs/architecture.md, "Consuming FaifoQt").
    include(GNUInstallDirs)
    include(CMakePackageConfigHelpers)
    set(faifoqt_install_targets faifoqt_tokens faifoqt_icons)
    if(FAIFOQT_BUILD_WIDGETS)
        list(APPEND faifoqt_install_targets faifoqt_widgets)
    endif()
    install(TARGETS ${faifoqt_install_targets} EXPORT FaifoQtTargets
        ARCHIVE DESTINATION ${CMAKE_INSTALL_LIBDIR}
        INCLUDES DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/FaifoQt
    )
    install(FILES src/tokens/FaifoTokens.h src/tokens/FaifoAppearance.h src/tokens/FaifoRecipes.h
                  src/tokens/FaifoProfile.h src/tokens/FaifoConversationRecipes.h
                  src/tokens/FaifoSidebarTreeProfile.h src/tokens/FaifoSidebarTreeRecipes.h
                  src/tokens/FaifoRichRecipes.h src/tokens/FaifoMarkdown.h src/tokens/FaifoSyntax.h
                  src/tokens/FaifoSurfaceRecipes.h
                  src/tokens/FaifoControlRecipes.h
                  src/tokens/FaifoChatRecipes.h
                  src/tokens/FaifoLightboxRecipes.h
                  src/icons/FaifoIcons.h
        DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/FaifoQt)
    if(FAIFOQT_BUILD_WIDGETS)
        install(FILES src/widgets/FaifoStyle.h src/widgets/FaifoButton.h src/widgets/FaifoBadge.h
                      src/widgets/FaifoTag.h src/widgets/FaifoIcon.h src/widgets/FaifoTextField.h
                      src/widgets/FaifoSelect.h src/widgets/FaifoToggle.h src/widgets/FaifoChoice.h
                      src/widgets/FaifoFieldRow.h src/widgets/FaifoBanner.h src/widgets/FaifoToast.h
                      src/widgets/FaifoDialog.h src/widgets/FaifoNavItem.h
                      src/widgets/FaifoSegmentedControl.h src/widgets/FaifoActivityIndicator.h
                      src/widgets/FaifoAnimationClock.h
                      src/widgets/FaifoEmptyState.h src/widgets/FaifoConversationRow.h
                      src/widgets/FaifoComposer.h src/widgets/FaifoTranscript.h
                      src/widgets/FaifoActivityRow.h src/widgets/FaifoMarkdownView.h
                      src/widgets/FaifoMentionPicker.h
                      src/widgets/FaifoThemeCard.h
                      src/widgets/FaifoUpdateCard.h
                      src/widgets/FaifoTaskBar.h
                      src/widgets/FaifoDiffView.h
                      src/widgets/FaifoChangedFiles.h
                      src/widgets/FaifoFileRow.h
                      src/widgets/FaifoCommandPalette.h
                      src/widgets/FaifoChrome.h
                      src/widgets/FaifoRouteTabs.h
                      src/widgets/FaifoTreeItem.h src/widgets/FaifoSidebarTree.h
                      src/widgets/FaifoAvatar.h
                      src/widgets/FaifoStepSlider.h
                      src/widgets/FaifoGallery.h
                      src/widgets/FaifoActivityGroup.h
                      src/widgets/FaifoQuestionCard.h
                      src/widgets/FaifoSuggestion.h
                      src/widgets/FaifoAttachmentChip.h
                      src/widgets/FaifoMeter.h
                      src/widgets/FaifoPopover.h
                      src/widgets/FaifoHoverCard.h
                      src/widgets/FaifoLightboxButton.h
                      src/widgets/FaifoLightboxThumb.h
                      src/widgets/FaifoLightbox.h
                      src/widgets/FaifoPrint.h
            DESTINATION ${CMAKE_INSTALL_INCLUDEDIR}/FaifoQt)
    endif()
    install(EXPORT FaifoQtTargets NAMESPACE FaifoQt:: DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/FaifoQt)
    configure_package_config_file(cmake/FaifoQtConfig.cmake.in
        "${CMAKE_CURRENT_BINARY_DIR}/FaifoQtConfig.cmake"
        INSTALL_DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/FaifoQt)
    write_basic_package_version_file("${CMAKE_CURRENT_BINARY_DIR}/FaifoQtConfigVersion.cmake"
        COMPATIBILITY SameMinorVersion)
    install(FILES "${CMAKE_CURRENT_BINARY_DIR}/FaifoQtConfig.cmake"
        "${CMAKE_CURRENT_BINARY_DIR}/FaifoQtConfigVersion.cmake"
        DESTINATION ${CMAKE_INSTALL_LIBDIR}/cmake/FaifoQt)
    install(FILES LICENSE DESTINATION ${CMAKE_INSTALL_DATADIR}/doc/FaifoQt)
    install(FILES third_party/faifo-design/LICENSE
        DESTINATION ${CMAKE_INSTALL_DATADIR}/doc/FaifoQt RENAME LICENSE.faifo-design)
    install(FILES third_party/porto-faifo-symbols/OFL.txt
        DESTINATION ${CMAKE_INSTALL_DATADIR}/doc/FaifoQt RENAME LICENSE.porto-faifo-symbols)
    install(FILES src/icons/kit/OFL.txt
        DESTINATION ${CMAKE_INSTALL_DATADIR}/doc/FaifoQt RENAME LICENSE.faifoqt-icons)
endif()
