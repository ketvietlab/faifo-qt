// SPDX-License-Identifier: MPL-2.0
// FaifoTheme's image viewer recipes (FaifoLightboxRecipes).
#include "FaifoTheme.h"
#include "FaifoThemeDetail.h"

#include "FaifoLightboxRecipes.h"

namespace faifo {
namespace {

using detail::scaleLengths;
using detail::themeOf;

static_assert(int(QuickTheme::LightboxTool::Fullscreen) == int(faifo::LightboxTool::Fullscreen));
static_assert(int(QuickTheme::LightboxTool::Print) == int(faifo::LightboxTool::Print));
static_assert(int(QuickTheme::LightboxTool::ZoomLevel) == int(faifo::LightboxTool::ZoomLevel));
static_assert(int(QuickTheme::LightboxThumbSize::Large) == int(faifo::LightboxThumbSize::Large));

} // namespace

QVariantMap QuickTheme::lightboxRecipe(bool dark, qreal zoom) const {
    QVariantMap recipe = toVariantMap(faifo::lightboxRecipe(themeOf(dark)));
    scaleLengths(recipe, zoom,
                 {u"toolbarPaddingBlock", u"toolbarPaddingInline", u"toolbarGap", u"counterPixels",
                  u"counterLineHeight", u"zoomLevelWidth", u"stagePaddingBlock",
                  u"stagePaddingInline", u"narrowStagePaddingInline", u"narrowWidth", u"navInset",
                  u"captionPixels", u"captionLineHeight", u"captionPaddingTop",
                  u"captionPaddingInline", u"captionPaddingBottom", u"placeholderIconSize",
                  u"swipeDistance"});
    return recipe;
}

QVariantMap QuickTheme::lightboxToolRecipe(bool dark, qreal zoom, bool hovered, bool pressed,
                                           bool enabled, bool focused) const {
    const InteractionState state{hovered, pressed, enabled, focused};
    QVariantMap recipe = toVariantMap(faifo::lightboxToolRecipe(state, themeOf(dark)));
    scaleLengths(recipe, zoom, {u"size", u"iconSize", u"focusWidth", u"focusOffset"});
    return recipe;
}

QVariantMap QuickTheme::lightboxThumbRecipe(bool dark, qreal zoom, int size, bool focused) const {
    QVariantMap recipe = toVariantMap(faifo::lightboxThumbRecipe(
        faifo::LightboxThumbSize(qBound(0, size, 2)), focused, themeOf(dark)));
    scaleLengths(recipe, zoom,
                 {u"size", u"radius", u"textPixels", u"lineHeight", u"focusWidth", u"focusOffset"});
    return recipe;
}

int QuickTheme::lightboxShownToolCount(const QVariantList& widths, qreal roundWidth, qreal gap,
                                       qreal available) const {
    QList<qreal> lengths;
    for (const QVariant& width : widths)
        lengths.append(width.toReal());
    return faifo::lightboxShownToolCount(lengths, roundWidth, gap, available);
}

} // namespace faifo
