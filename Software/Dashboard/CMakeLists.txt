cmake_minimum_required(VERSION 3.16)

project(Dashboard VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTORCC ON)

find_package(Qt6 REQUIRED COMPONENTS Gui Qml Quick QuickControls2 SerialPort)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appDashboard
    src/main.cpp
    src/usbdashreceiver.cpp
    src/usbdashreceiver.h
    assets.qrc
)

set_source_files_properties(
    qml/data/AppTheme.qml
    qml/data/Kart.qml
    qml/data/LogStore.qml
    qml/data/SprintTimer.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(appDashboard
    URI Dashboard
    VERSION 1.0
    QML_FILES
        qml/AppDrawer.qml
        qml/BottomBar.qml
        qml/Cluster.qml
        qml/FaultSheet.qml
        qml/Main.qml
        qml/StatusBar.qml
        qml/apps/BatteryApp.qml
        qml/apps/LogApp.qml
        qml/apps/SettingsApp.qml
        qml/apps/SprintApp.qml
        qml/apps/SystemApp.qml
        qml/apps/TripApp.qml
        qml/cards/KartCard.qml
        qml/cards/PowerCard.qml
        qml/cards/TripCard.qml
        qml/components/AppFrame.qml
        qml/components/ArcGauge.qml
        qml/components/BigTxt.qml
        qml/components/Icon.qml
        qml/components/KartView.qml
        qml/components/PushButton.qml
        qml/components/SegBar.qml
        qml/components/Slant.qml
        qml/components/SpeedDial.qml
        qml/components/Stat.qml
        qml/components/Txt.qml
        qml/data/AppTheme.qml
        qml/data/DemoDrive.qml
        qml/data/Kart.qml
        qml/data/LogStore.qml
        qml/data/SprintTimer.qml
)

target_include_directories(appDashboard PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src
    ${CMAKE_CURRENT_SOURCE_DIR}/../Shared
)

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
set_target_properties(appDashboard PROPERTIES
#    MACOSX_BUNDLE_GUI_IDENTIFIER com.example.appDashboard
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appDashboard
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
        Qt6::SerialPort
)

include(GNUInstallDirs)
install(TARGETS appDashboard
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
