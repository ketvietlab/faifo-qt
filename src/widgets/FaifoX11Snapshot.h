// SPDX-License-Identifier: MPL-2.0
#pragma once

#include <QPixmap>

QT_BEGIN_NAMESPACE
class QWidget;
QT_END_NAMESPACE

namespace faifo::detail {

// What an X11 window shows now, native children included. QScreen::grabWindow() reads the root
// window instead, which stays black under XWayland and holds any window in front elsewhere.
// Null where the window cannot be read.
QPixmap x11WindowSnapshot(const QWidget* window);

} // namespace faifo::detail
