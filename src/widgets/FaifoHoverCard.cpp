// SPDX-License-Identifier: MPL-2.0
#include "FaifoHoverCard.h"

#include "FaifoAppearance.h"
#include "FaifoButton.h"
#include "FaifoMarkdownView.h"
#include "FaifoProfile.h"
#include "FaifoRichRecipes.h"
#include "FaifoShadow.h"

#include <QBoxLayout>
#include <QCursor>
#include <QFontMetricsF>
#include <QLabel>
#include <QMouseEvent>
#include <QPainter>
#include <QScrollArea>
#include <QScrollBar>
#include <QStyle>
#include <QTextDocument>
#include <QTimer>
#include <QtMath>

#include <initializer_list>

namespace faifo {
namespace {

qreal scaled(qreal length) { return Appearance::instance().scaled(length); }

// How long the pointer may be outside both the target and the card, crossing the gap between
// them, before the card closes.
constexpr int kLeaveGraceMs = 300;

} // namespace

HoverCard::HoverCard(QWidget* parent)
    : QWidget(parent), scroll_(new QScrollArea(this)), content_(new QWidget),
      column_(new QVBoxLayout(content_)), code_(new CodeBlock(QString(), QString(), content_)),
      markdown_(new MarkdownText(QString(), content_)), footer_(new QLabel(content_)) {
    setAttribute(Qt::WA_TranslucentBackground);
    setFocusPolicy(Qt::NoFocus);
    setMouseTracking(true);
    hide();

    code_->copyButton()->hide();
    code_->hide();
    markdown_->hide();
    footer_->setWordWrap(true);
    footer_->setTextInteractionFlags(Qt::TextSelectableByMouse);
    footer_->hide();
    connect(markdown_, &QTextBrowser::anchorClicked, this, &HoverCard::linkActivated);

    column_->addWidget(code_);
    column_->addWidget(markdown_);
    column_->addWidget(footer_);
    column_->addStretch(1);

    scroll_->setWidget(content_);
    scroll_->setWidgetResizable(true);
    scroll_->setFrameShape(QFrame::NoFrame);
    scroll_->setHorizontalScrollBarPolicy(Qt::ScrollBarAlwaysOff);
    scroll_->viewport()->setAutoFillBackground(false);
    content_->setAutoFillBackground(false);
    auto* outer = new QVBoxLayout(this);
    outer->setSpacing(0);
    outer->addWidget(scroll_);

    connect(&Appearance::instance(), &Appearance::themeChanged, this, &HoverCard::applyRecipe);
    connect(&Appearance::instance(), &Appearance::zoomChanged, this, &HoverCard::applyRecipe);
    applyRecipe();
}

void HoverCard::setCode(const QString& code, const QString& language) {
    code_->setCode(code);
    code_->setLanguage(language);
    code_->setVisible(!code.isEmpty());
    updateGeometry();
    if (isVisible())
        place();
}

void HoverCard::setMarkdown(const QString& markdown) {
    markdown_->setMarkdownText(markdown);
    markdown_->setVisible(!markdown.isEmpty());
    updateGeometry();
    if (isVisible())
        place();
}

void HoverCard::setFooter(const QString& text) {
    footer_->setText(text);
    footer_->setVisible(!text.isEmpty());
    updateGeometry();
    if (isVisible())
        place();
}

void HoverCard::clear() {
    setCode({});
    setMarkdown({});
    setFooter({});
}

QString HoverCard::code() const { return code_->isVisibleTo(this) ? code_->code() : QString(); }

QString HoverCard::markdown() const {
    return markdown_->isVisibleTo(this) ? markdown_->markdown() : QString();
}

QString HoverCard::footer() const {
    return footer_->isVisibleTo(this) ? footer_->text() : QString();
}

HoverCardRecipe HoverCard::recipe() const {
    return hoverCardRecipe(Appearance::instance().theme());
}

QMargins HoverCard::shadowMargins() const {
    const QMarginsF m = detail::shadowMargins(detail::scaled(recipe().shadow));
    return {qCeil(m.left()), qCeil(m.top()), qCeil(m.right()), qCeil(m.bottom())};
}

HoverCard::Measure HoverCard::measure() const {
    const HoverCardRecipe r = recipe();
    const QMargins shadow = shadowMargins();
    const int padding = qRound(scaled(r.padding)) + 1;
    const int maxInner = qRound(scaled(r.maxWidth)) - 2 * padding;

    // As wide as the content wants, up to the recipe's limit.
    qreal natural = 0;
    if (code_->isVisibleTo(this)) {
        const CodeBlockRecipe c = codeBlockRecipe(Appearance::instance().theme());
        QFont mono(Profile::current().monoFamily());
        mono.setPixelSize(qRound(scaled(c.fontPixels)));
        const QFontMetricsF metrics(mono);
        qreal widest = 0;
        for (const QString& line : code_->code().split(QLatin1Char('\n')))
            widest = qMax(widest, metrics.horizontalAdvance(line));
        natural = qMax(natural, widest + 2 * scaled(c.padding) + 2 * scaled(c.margin) + 2);
    }
    if (markdown_->isVisibleTo(this)) {
        QTextDocument* copy = markdown_->document()->clone();
        copy->setTextWidth(-1);
        natural = qMax(natural, copy->idealWidth() + 2);
        delete copy;
    }
    if (footer_->isVisibleTo(this))
        natural = qMax(natural, QFontMetricsF(footer_->font()).horizontalAdvance(footer_->text()));
    const int inner = qBound(qRound(scaled(r.maxWidth) / 4), qCeil(natural), qMax(1, maxInner));

    // Asks the parts, not the layout: the layout also applies the heights the parts keep from the
    // width and text they were last laid out with.
    int contentHeight = 0;
    int parts = 0;
    for (const QWidget* part : std::initializer_list<const QWidget*>{code_, markdown_, footer_}) {
        if (!part->isVisibleTo(this))
            continue;
        contentHeight += part->heightForWidth(inner);
        ++parts;
    }
    contentHeight += qMax(0, parts - 1) * column_->spacing();
    const int maxInnerHeight = qMax(0, qRound(scaled(r.maxHeight)) - 2 * padding);
    const bool fits = contentHeight <= maxInnerHeight;
    // A scroll bar takes its room from the content, unless it is drawn over it.
    const QScrollBar* bar = scroll_->verticalScrollBar();
    const int barWidth = qMax(
        0, bar->sizeHint().width() -
               bar->style()->pixelMetric(QStyle::PM_ScrollView_ScrollBarOverlap, nullptr, bar));
    return {{inner + 2 * padding + shadow.left() + shadow.right(),
             qMin(contentHeight, maxInnerHeight) + 2 * padding + shadow.top() + shadow.bottom()},
            fits ? inner : inner - barWidth,
            fits};
}

QSize HoverCard::sizeHint() const { return measure().size; }

void HoverCard::applyRecipe() {
    const HoverCardRecipe r = recipe();
    const QMargins shadow = shadowMargins();
    const int padding = qRound(scaled(r.padding)) + 1;
    layout()->setContentsMargins(shadow.left() + padding, shadow.top() + padding,
                                 shadow.right() + padding, shadow.bottom() + padding);
    column_->setContentsMargins(0, 0, 0, 0);
    column_->setSpacing(qRound(scaled(r.gap)));

    QFont font = this->font();
    font.setPixelSize(qRound(scaled(r.footerPixels)));
    footer_->setFont(font);
    QPalette palette = footer_->palette();
    palette.setColor(QPalette::WindowText, r.muted);
    footer_->setPalette(palette);
    QPalette transparent = scroll_->palette();
    transparent.setColor(QPalette::Window, Qt::transparent);
    scroll_->setPalette(transparent);

    updateGeometry();
    if (isVisible())
        place();
    update();
}

void HoverCard::showFor(QWidget* anchor, const QRect& target) {
    watch(false);
    anchor_ = anchor;
    window_ = anchor ? anchor->window() : nullptr;
    target_ = target;
    if (!window_)
        return;
    if (parentWidget() != window_)
        setParent(window_);
    watch(true);
    applyRecipe();
    scroll_->verticalScrollBar()->setValue(0);
    place();
    show();
    raise();
}

void HoverCard::place() {
    if (!anchor_ || !window_)
        return;
    const auto [size, contentWidth, fits] = measure();
    // A scroll bar from an earlier, narrower layout wraps the text, which then keeps the bar.
    // Content that fits the card never needs one.
    scroll_->setVerticalScrollBarPolicy(fits ? Qt::ScrollBarAlwaysOff : Qt::ScrollBarAsNeeded);
    // The parts keep the height of their last layout until they are resized. Give them the one for
    // this width.
    code_->setMinimumHeight(code_->heightForWidth(contentWidth));
    markdown_->setFixedHeight(markdown_->heightForWidth(contentWidth));
    const QMargins shadow = shadowMargins();
    const int offset = qRound(scaled(recipe().offset));
    const QRect target(anchor_->mapTo(window_.data(), target_.topLeft()), target_.size());
    const QRect bounds = window_->rect();

    int x = target.left() - shadow.left();
    x = qMin(x, bounds.right() + 1 + shadow.right() - size.width());
    x = qMax(-shadow.left(), x);
    // Below the target when it fits, otherwise above it, otherwise wherever there is more room.
    const int below = target.bottom() + 1 + offset - shadow.top();
    const int above = target.top() - offset - size.height() + shadow.bottom();
    int y = below;
    if (below + size.height() - shadow.bottom() > bounds.bottom() + 1) {
        const bool fitsAbove = above + shadow.top() >= 0;
        const int roomBelow = bounds.bottom() - target.bottom();
        y = fitsAbove || target.top() > roomBelow ? above : below;
    }
    setGeometry(x, y, size.width(), size.height());
}

bool HoverCard::pointerInside(const QPoint& global) const {
    if (isVisible() && rect().marginsRemoved(shadowMargins()).contains(mapFromGlobal(global)))
        return true;
    return anchor_ && target_.contains(anchor_->mapFromGlobal(global));
}

void HoverCard::watch(bool on) {
    for (QWidget* widget = anchor_.data(); widget; widget = widget->parentWidget()) {
        if (on)
            widget->installEventFilter(this);
        else
            widget->removeEventFilter(this);
        if (widget == window_)
            break;
    }
}

void HoverCard::dismiss() {
    if (isVisible())
        hide();
}

void HoverCard::hideEvent(QHideEvent* event) {
    QWidget::hideEvent(event);
    watch(false);
    emit closed();
}

bool HoverCard::eventFilter(QObject* watched, QEvent* event) {
    if (!isVisible())
        return QWidget::eventFilter(watched, event);
    switch (event->type()) {
    case QEvent::KeyPress:
    case QEvent::Wheel:
    case QEvent::WindowDeactivate:
        dismiss();
        break;
    case QEvent::Hide:
        if (watched == anchor_.data())
            dismiss();
        break;
    case QEvent::MouseButtonPress: {
        const auto* mouse = static_cast<QMouseEvent*>(event);
        if (!pointerInside(mouse->globalPosition().toPoint()))
            dismiss();
        break;
    }
    case QEvent::MouseMove:
    case QEvent::Leave:
        if (watched == anchor_.data() && !pointerInside(QCursor::pos())) {
            QTimer::singleShot(kLeaveGraceMs, this, [this] {
                if (!pointerInside(QCursor::pos()))
                    dismiss();
            });
        }
        break;
    case QEvent::Resize:
        if (watched == window_.data())
            place();
        break;
    default:
        break;
    }
    return QWidget::eventFilter(watched, event);
}

void HoverCard::leaveEvent(QEvent* event) {
    QWidget::leaveEvent(event);
    QTimer::singleShot(kLeaveGraceMs, this, [this] {
        if (!pointerInside(QCursor::pos()))
            dismiss();
    });
}

void HoverCard::paintEvent(QPaintEvent*) {
    const HoverCardRecipe r = recipe();
    const QRectF surface = QRectF(rect()).marginsRemoved(QMarginsF(shadowMargins()));
    const qreal radius = scaled(r.radius);
    QPainter painter(this);
    painter.setRenderHint(QPainter::Antialiasing);
    detail::paintShadow(painter, surface, radius, detail::scaled(r.shadow));
    painter.setPen(QPen(r.border, 1));
    painter.setBrush(r.background);
    painter.drawRoundedRect(surface.adjusted(0.5, 0.5, -0.5, -0.5), radius, radius);
}

} // namespace faifo
