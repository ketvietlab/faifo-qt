// SPDX-License-Identifier: MPL-2.0
#include "FaifoX11Snapshot.h"

#include <QGuiApplication>
#include <QImage>
#include <QPalette>
#include <QSysInfo>
#include <QWidget>

#include <xcb/xcb.h>

#include <cstdlib>
#include <memory>

namespace faifo::detail {
namespace {

struct FreeReply {
    void operator()(void* reply) const { std::free(reply); }
};
template <typename Reply> using XcbReply = std::unique_ptr<Reply, FreeReply>;

} // namespace

QPixmap x11WindowSnapshot(const QWidget* window) {
    const auto* x11 = qGuiApp->nativeInterface<QNativeInterface::QX11Application>();
    xcb_connection_t* connection = x11 ? x11->connection() : nullptr;
    const auto id = xcb_window_t(window->internalWinId());
    if (!connection || !id)
        return {};
    const XcbReply<xcb_get_geometry_reply_t> geometry(
        xcb_get_geometry_reply(connection, xcb_get_geometry(connection, id), nullptr));
    // The two depths Qt gives a window on a true colour screen, both sent as 32-bit pixels.
    if (!geometry || (geometry->depth != 24 && geometry->depth != 32))
        return {};
    const int width = geometry->width;
    const int height = geometry->height;

    // Reading the window itself fails when part of it is off the screen; copying it does not.
    // The server cannot copy a part it does not hold, so that shows the window's plain colour.
    const xcb_pixmap_t pixmap = xcb_generate_id(connection);
    xcb_create_pixmap(connection, geometry->depth, pixmap, id, geometry->width, geometry->height);
    const xcb_gcontext_t gc = xcb_generate_id(connection);
    const uint32_t values[] = {window->palette().color(QPalette::Window).rgba(),
                               XCB_SUBWINDOW_MODE_INCLUDE_INFERIORS, 0};
    xcb_create_gc(connection, gc, pixmap,
                  XCB_GC_FOREGROUND | XCB_GC_SUBWINDOW_MODE | XCB_GC_GRAPHICS_EXPOSURES, values);
    const xcb_rectangle_t all{0, 0, geometry->width, geometry->height};
    xcb_poly_fill_rectangle(connection, pixmap, gc, 1, &all);
    xcb_copy_area(connection, id, pixmap, gc, 0, 0, 0, 0, geometry->width, geometry->height);
    const XcbReply<xcb_get_image_reply_t> reply(
        xcb_get_image_reply(connection,
                            xcb_get_image(connection, XCB_IMAGE_FORMAT_Z_PIXMAP, pixmap, 0, 0,
                                          geometry->width, geometry->height, ~0U),
                            nullptr));
    xcb_free_gc(connection, gc);
    xcb_free_pixmap(connection, pixmap);

    const bool sameByteOrder =
        (xcb_get_setup(connection)->image_byte_order == XCB_IMAGE_ORDER_LSB_FIRST) ==
        (QSysInfo::ByteOrder == QSysInfo::LittleEndian);
    if (!reply || !sameByteOrder ||
        qint64(xcb_get_image_data_length(reply.get())) < qint64(width) * height * 4)
        return {};
    const QImage image(xcb_get_image_data(reply.get()), width, height, qsizetype(width) * 4,
                       geometry->depth == 32 ? QImage::Format_ARGB32_Premultiplied
                                             : QImage::Format_RGB32);
    // The image borrows the reply's pixels, so the pixmap takes its own copy.
    QPixmap result = QPixmap::fromImage(image.copy());
    result.setDevicePixelRatio(window->devicePixelRatio());
    return result;
}

} // namespace faifo::detail
