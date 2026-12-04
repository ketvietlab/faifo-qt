// SPDX-License-Identifier: MPL-2.0
#include "FaifoSegmentedControl.h"

#include "FaifoAppearance.h"
#include "FaifoIcons.h"
#include "FaifoShadow.h"

#include <QAccessible>
#include <QHelpEvent>
#include <QKeyEvent>
#include <QPainter>
#include <QToolTip>
#include <QtMath>

#include <algorithm>

namespace faifo {

SegmentedControl::SegmentedControl(const QStringList& options, QWidget* parent)
    : QWidget(parent), options_(options) {
    setFocusPolicy(Qt::StrongFocus);
    setMouseTracking(true);
    setSizePolicy(QSizePolicy::Fixed, QSizePolicy::Fixed);
    setAccessibleName(tr("Options"));
    connect(&Appearance::instance(), &Appearance::themeChanged, this,
            qOverload<>(&QWidget::update));
    connect(&Appearance::instance(), &Appearance::zoomChanged, this, &QWidget::updateGeometry);
}

void SegmentedControl::setOptions(const QStringList& options) {
    options_ = options;
    current_ = current_ < 0 ? -1 : qBound(0, current_, qMax(0, int(options_.size()) - 1));
    updateGeometry();
    update();
}

void SegmentedControl::setCurrentIndex(int index) {
    if (index < -1 || index >= options_.size() || index == current_)
        return;
    current_ = index;
    update();
    emit currentChanged(index);
}

void SegmentedControl::activate(const int index) {
    if (index < 0 || index >= options_.size())
        return;
    setCurrentIndex(index);
    emit activated(index);
}

void SegmentedControl::setExpanding(bool expanding) {
    expanding_ = expanding;
    setSizePolicy(expanding ? QSizePolicy::Expanding : QSizePolicy::Fixed, QSizePolicy::Fixed);
    update();
}

void SegmentedControl::setIcons(const QStringList& codes) {
    icons_ = codes;
    updateGeometry();
    update();
}

void SegmentedControl::setIconOnly(bool iconOnly) {
    iconOnly_ = iconOnly;
    updateGeometry();
    update();
}

void SegmentedControl::setPreviewHovered(std::optional<int> index) {
    previewHovered_ = index;
    update();
}

QFont SegmentedControl::segmentFont() const {
    QFont result = font();
    const SegmentRecipe r = segmentRecipe(false, {}, Appearance::instance().theme());
    result.setPixelSize(qRound(Appearance::instance().scaled(r.fontPixels)));
    return result;
}

qreal SegmentedControl::naturalWidth(int index) const {
    const Appearance& a = Appearance::instance();
    const SegmentRecipe r = segmentRecipe(false, {}, a.theme());
    qreal content = 0;
    if (!iconAt(index).isEmpty())
        content += a.scaled(r.iconSize) + (showsText(index) ? a.scaled(r.iconGap) : 0);
    if (showsText(index))
        content += QFontMetricsF(segmentFont()).horizontalAdvance(options_.at(index));
    return qCeil(content + 2 * a.scaled(r.paddingInline));
}

QSize SegmentedControl::sizeHint() const {
    const Appearance& a = Appearance::instance();
    const SegmentedRecipe track = segmentedRecipe(a.theme());
    const SegmentRecipe r = segmentRecipe(false, {}, a.theme());
    qreal width = 2 * a.scaled(track.padding);
    for (int i = 0; i < options_.size(); ++i)
        width += naturalWidth(i) + (i ? a.scaled(track.spacing) : 0);
    // An icon never makes a segment shorter than a text one beside it, nor clips the icon.
    const bool icons =
        std::any_of(icons_.cbegin(), icons_.cend(), [](const QString& c) { return !c.isEmpty(); });
    const qreal content =
        qMax(QFontMetricsF(segmentFont()).height(), icons ? a.scaled(r.iconSize) : 0.0);
    const qreal height = 2 * a.scaled(track.padding) + 2 * a.scaled(r.paddingBlock) + content;
    return {qCeil(width), qCeil(height)};
}

QRect SegmentedControl::segmentRect(int index) const {
    const Appearance& a = Appearance::instance();
    const SegmentedRecipe track = segmentedRecipe(a.theme());
    const qreal padding = a.scaled(track.padding);
    const qreal spacing = a.scaled(track.spacing);
    const qreal inner = width() - 2 * padding - spacing * qMax(0, int(options_.size()) - 1);
    qreal x = padding;
    for (int i = 0; i < index; ++i)
        x += (expanding_ ? inner / options_.size() : naturalWidth(i)) + spacing;
    const qreal w = expanding_ ? inner / options_.size() : naturalWidth(index);
    return QRectF(x, padding, w, height() - 2 * padding).toAlignedRect();
}

int SegmentedControl::segmentAt(const QPoint& position) const {
    for (int i = 0; i < options_.size(); ++i)
        if (segmentRect(i).contains(position))
            return i;
    return -1;
}

void SegmentedControl::paintEvent(QPaintEvent*) {
    const Appearance& a = Appearance::instance();
    const SegmentedRecipe track = segmentedRecipe(a.theme());
    QPainter painter(this);
    painter.setRenderHint(QPainter::Antialiasing);
    if (!isEnabled())
        painter.setOpacity(segmentRecipe(false, {false, false, false, false}, a.theme()).opacity);
    const qreal trackRadius = a.scaled(track.radius);
    painter.setPen(QPen(track.border, 1));
    painter.setBrush(track.background);
    painter.drawRoundedRect(QRectF(rect()).adjusted(0.5, 0.5, -0.5, -0.5), trackRadius,
                            trackRadius);

    const int hovered = previewHovered_.value_or(hovered_);
    painter.setFont(segmentFont());
    for (int i = 0; i < options_.size(); ++i) {
        const InteractionState state{i == hovered, false, isEnabled(), hasFocus() && i == current_};
        const SegmentRecipe r = segmentRecipe(i == current_, state, a.theme());
        const QRectF segment(segmentRect(i));
        const qreal radius = a.scaled(r.radius);
        if (r.background.alpha()) {
            detail::paintShadow(painter, segment, radius, detail::scaled(r.shadow));
            painter.setPen(Qt::NoPen);
            painter.setBrush(r.background);
            painter.drawRoundedRect(segment, radius, radius);
        }
        if (r.focusRing.alpha()) {
            painter.setPen(QPen(r.focusRing, 2));
            painter.setBrush(Qt::NoBrush);
            painter.drawRoundedRect(segment.adjusted(1, 1, -1, -1), radius, radius);
        }
        const QString code = iconAt(i);
        if (code.isEmpty()) {
            painter.setPen(r.text);
            painter.drawText(segment, Qt::AlignCenter, options_.at(i));
            continue;
        }
        // The icon and the label are centred together.
        const qreal box = a.scaled(r.iconSize);
        const bool text = showsText(i);
        const qreal textWidth =
            text ? QFontMetricsF(painter.font()).horizontalAdvance(options_.at(i)) : 0;
        const qreal content = box + (text ? a.scaled(r.iconGap) + textWidth : 0);
        const qreal x = segment.center().x() - content / 2;
        painter.drawPixmap(QPointF(qRound(x), qRound(segment.center().y() - box / 2)),
                           Icons::pixmap(code, box, devicePixelRatioF(), r.text));
        if (text) {
            painter.setPen(r.text);
            painter.drawText(QRectF(x + box + a.scaled(r.iconGap), segment.top(), textWidth + 1,
                                    segment.height()),
                             Qt::AlignLeft | Qt::AlignVCenter, options_.at(i));
        }
    }
}

bool SegmentedControl::event(QEvent* event) {
    if (event->type() == QEvent::ToolTip) {
        auto* help = static_cast<QHelpEvent*>(event);
        const int index = segmentAt(help->pos());
        if (index >= 0 && !showsText(index))
            QToolTip::showText(help->globalPos(), options_.at(index), this, segmentRect(index));
        else
            QToolTip::hideText();
        return true;
    }
    return QWidget::event(event);
}

void SegmentedControl::mouseMoveEvent(QMouseEvent* event) {
    const int index = segmentAt(event->position().toPoint());
    if (index != hovered_) {
        hovered_ = index;
        update();
    }
    QWidget::mouseMoveEvent(event);
}

void SegmentedControl::mousePressEvent(QMouseEvent* event) {
    if (event->button() == Qt::LeftButton) {
        activate(segmentAt(event->position().toPoint()));
        event->accept();
        return;
    }
    QWidget::mousePressEvent(event);
}

void SegmentedControl::leaveEvent(QEvent* event) {
    hovered_ = -1;
    update();
    QWidget::leaveEvent(event);
}

void SegmentedControl::keyPressEvent(QKeyEvent* event) {
    const int last = int(options_.size()) - 1;
    const bool rtl = layoutDirection() == Qt::RightToLeft;
    // With nothing selected, either arrow starts at the first option.
    int target = current_;
    switch (event->key()) {
    case Qt::Key_Left:
        target = current_ < 0 ? 0 : qMax(0, current_ + (rtl ? 1 : -1));
        break;
    case Qt::Key_Right:
        target = current_ < 0 ? 0 : qMin(last, current_ + (rtl ? -1 : 1));
        break;
    case Qt::Key_Home:
        target = 0;
        break;
    case Qt::Key_End:
        target = last;
        break;
    default:
        QWidget::keyPressEvent(event);
        return;
    }
    if (target != current_)
        activate(target);
    event->accept();
}

} // namespace faifo
