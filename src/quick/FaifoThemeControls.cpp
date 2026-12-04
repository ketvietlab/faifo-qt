// SPDX-License-Identifier: MPL-2.0
// Controls and chrome (FaifoControlRecipes).
#include "FaifoControlRecipes.h"
#include "FaifoTheme.h"
#include "FaifoThemeDetail.h"

namespace faifo {

using detail::kShadowLengths;
using detail::scaleLengths;
using detail::themeOf;

QVariantMap QuickTheme::sliderRecipe(bool dark, qreal zoom, bool hovered, bool pressed,
                                     bool enabled, bool focused) const {
    const InteractionState state{hovered, pressed, enabled, focused};
    QVariantMap recipe = toVariantMap(faifo::sliderRecipe(state, themeOf(dark)));
    scaleLengths(recipe, zoom,
                 {u"height", u"trackHeight", u"handleSize", u"handleBorderWidth", u"labelPixels",
                  u"rangePixels", u"headerGap", u"labelsGap", u"notchHeight", u"notchTrackHeight",
                  u"notchInset", u"notchDotSize", u"notchThumbSize", u"notchRingWidth",
                  u"focusRingWidth"});
    return recipe;
}

qreal QuickTheme::stepNotchCentre(qreal width, qreal inset, int count, int index) const {
    return faifo::stepNotchCentre(width, inset, count, index);
}

int QuickTheme::stepNotchNearest(qreal x, qreal width, qreal inset, int count) const {
    return faifo::stepNotchNearest(x, width, inset, count);
}

QVariantMap QuickTheme::avatarRecipe(bool dark, qreal zoom) const {
    QVariantMap recipe = toVariantMap(faifo::avatarRecipe(themeOf(dark)));
    scaleLengths(recipe, zoom, {u"size", u"fontPixels"});
    return recipe;
}

QVariantMap QuickTheme::treeItemRecipe(bool dark, qreal zoom, bool selected, bool hovered,
                                       bool pressed, bool enabled, bool focused) const {
    const InteractionState state{hovered, pressed, enabled, focused};
    QVariantMap recipe = toVariantMap(faifo::treeItemRecipe(selected, state, themeOf(dark)));
    scaleLengths(recipe, zoom,
                 {u"paddingBlock", u"paddingInline", u"spacing", u"radius", u"iconSize",
                  u"iconOffset", u"titlePixels", u"detailPixels", u"activityPixels",
                  u"activityIconSize", u"activityGap", u"activityOffset", u"countPixels"});
    return recipe;
}

QVariantMap QuickTheme::groupHeaderRecipe(bool dark, qreal zoom, bool selected, bool hovered,
                                          bool pressed, bool enabled, bool focused) const {
    const InteractionState state{hovered, pressed, enabled, focused};
    QVariantMap recipe = toVariantMap(faifo::groupHeaderRecipe(selected, state, themeOf(dark)));
    scaleLengths(recipe, zoom,
                 {u"height", u"paddingStart", u"paddingEnd", u"spacing", u"nameGap", u"iconSize",
                  u"fontPixels", u"actionSize"});
    return recipe;
}

QVariantMap QuickTheme::routeTabRecipe(bool dark, qreal zoom, bool active, bool hovered,
                                       bool pressed, bool enabled, bool focused) const {
    const InteractionState state{hovered, pressed, enabled, focused};
    QVariantMap recipe = toVariantMap(faifo::routeTabRecipe(active, state, themeOf(dark)));
    scaleLengths(recipe, zoom,
                 {u"fontPixels", u"paddingTop", u"paddingBottom", u"indicatorHeight", u"spacing"});
    return recipe;
}

QVariantMap QuickTheme::statusBarRecipe(bool dark, qreal zoom) const {
    QVariantMap recipe = toVariantMap(faifo::statusBarRecipe(themeOf(dark)));
    scaleLengths(
        recipe, zoom,
        {u"height", u"paddingInline", u"fontPixels", u"iconSize", u"itemGap", u"groupGap"});
    return recipe;
}

QVariantMap QuickTheme::breadcrumbRecipe(bool dark, qreal zoom) const {
    QVariantMap recipe = toVariantMap(faifo::breadcrumbRecipe(themeOf(dark)));
    scaleLengths(recipe, zoom,
                 {u"height", u"paddingInline", u"spacing", u"fontPixels", u"iconSize"});
    return recipe;
}

QVariantMap QuickTheme::paneHeaderRecipe(bool dark, qreal zoom) const {
    QVariantMap recipe = toVariantMap(faifo::paneHeaderRecipe(themeOf(dark)));
    scaleLengths(
        recipe, zoom,
        {u"height", u"paddingStart", u"paddingEnd", u"spacing", u"fontPixels", u"iconSize"});
    return recipe;
}

} // namespace faifo
