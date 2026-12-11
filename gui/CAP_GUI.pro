# ------------------------------------------------------------
# CAP - GUI version (Qt Quick / QML)
# Visual Studio project (CAP_GUI.vcxproj) is made from this file
# by tools\make_gui_project.ps1
# ------------------------------------------------------------

QT += quick quickcontrols2
# core-private: for Qt's zip writer (the Excel export writes an .xlsx file)
QT += core-private
CONFIG += c++17
TEMPLATE = app
TARGET = CAP_GUI

# The program is placed next to the console program
DESTDIR = $$PWD/../build/gui

msvc: QMAKE_CXXFLAGS += /utf-8

SOURCES += \
    main.cpp \
    Backend.cpp \
    qrcodegen/qrcodegen.cpp

HEADERS += \
    Backend.h \
    ../core/cap.h \
    ../os/os_features.h \
    qrcodegen/qrcodegen.hpp

RESOURCES += gui.qrc
