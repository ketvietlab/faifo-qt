// SPDX-License-Identifier: MPL-2.0
#pragma once

#include "FaifoRecipes.h"

#include <QPointer>
#include <QWidget>

class QLabel;
class QScrollArea;
class QVBoxLayout;

namespace faifo {

class CodeBlock;
class MarkdownText;

// A card about the thing under the pointer, such as a symbol in a code editor: a code block
// (the signature), Markdown prose and a muted footer, each shown only when set. showFor() places
// it below a target rectangle of an anchor widget, or above it when there is no room, inside the
// anchor's window. The pointer can move into the card to select or scroll; the card closes when
// the pointer leaves both the target and the card, on a key press, a click elsewhere, a scroll of
// the anchor or when the anchor hides. For a scroll area, the anchor is its viewport; the card
// also watches the anchor's ancestors, which receive its key presses. Colours and metrics come from
// faifo::hoverCardRecipe.
class HoverCard final : public QWidget {
    Q_OBJECT
  public:
    explicit HoverCard(QWidget* parent = nullptr);

    void setCode(const QString& code, const QString& language = {});
    void setMarkdown(const QString& markdown);
    void setFooter(const QString& text);
    void clear();
    [[nodiscard]] QString code() const;
    [[nodiscard]] QString markdown() const;
    [[nodiscard]] QString footer() const;

    // `target` is in `anchor` coordinates.
    void showFor(QWidget* anchor, const QRect& target);
    [[nodiscard]] QRect target() const { return target_; }
    [[nodiscard]] QMargins shadowMargins() const;
    [[nodiscard]] HoverCardRecipe recipe() const;
    [[nodiscard]] QSize sizeHint() const override;

  signals:
    void linkActivated(const QUrl& url);
    void closed();

  public slots:
    void dismiss();

  protected:
    void paintEvent(QPaintEvent* event) override;
    void hideEvent(QHideEvent* event) override;
    void leaveEvent(QEvent* event) override;
    bool eventFilter(QObject* watched, QEvent* event) override;

  private:
    struct Measure {
        QSize size;           // the card with its shadow
        int contentWidth = 0; // beside the scroll bar, if any
        bool fits = false;    // all the content shows without scrolling
    };
    [[nodiscard]] Measure measure() const;
    void applyRecipe();
    void place();
    void watch(bool on);
    [[nodiscard]] bool pointerInside(const QPoint& global) const;

    QScrollArea* scroll_;
    QWidget* content_;
    QVBoxLayout* column_;
    CodeBlock* code_;
    MarkdownText* markdown_;
    QLabel* footer_;
    QPointer<QWidget> anchor_;
    QPointer<QWidget> window_;
    QRect target_;
};

} // namespace faifo
