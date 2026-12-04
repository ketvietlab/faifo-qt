// SPDX-License-Identifier: MPL-2.0
#pragma once

#include "FaifoRecipes.h"

#include <QWidget>

#include <optional>

namespace faifo {

// Segmented control (`.pill-tabs`): one selected option on a subtle track. Arrow keys,
// Home and End move the selection; clicks select. A segment can lead with a Porto Faifo Symbols
// icon (setIcons()), or show the icon alone (setIconOnly()), when its text is the tooltip and the
// accessible name. Index -1 selects no option, as when the control switches between places and
// the current one is elsewhere. Colours and metrics come from faifo::segmentedRecipe and
// faifo::segmentRecipe.
class SegmentedControl final : public QWidget {
    Q_OBJECT
    Q_PROPERTY(int currentIndex READ currentIndex WRITE setCurrentIndex NOTIFY currentChanged)
  public:
    explicit SegmentedControl(const QStringList& options = {}, QWidget* parent = nullptr);

    [[nodiscard]] QStringList options() const { return options_; }
    void setOptions(const QStringList& options);
    [[nodiscard]] int currentIndex() const { return current_; }
    // -1 leaves every option unselected.
    void setCurrentIndex(int index);
    // Stretches segments to share the width equally (`.provider-tabs .btn { flex: 1 }`).
    void setExpanding(bool expanding);
    // Porto Faifo Symbols codes, one per option in the same order; an empty code leaves that
    // segment without an icon.
    [[nodiscard]] QStringList icons() const { return icons_; }
    void setIcons(const QStringList& codes);
    // Segments with an icon show it alone; their text becomes the tooltip.
    [[nodiscard]] bool iconOnly() const { return iconOnly_; }
    void setIconOnly(bool iconOnly);

    // Pins the hovered segment for documentation pages; std::nullopt returns to live state.
    void setPreviewHovered(std::optional<int> index);

    [[nodiscard]] QSize sizeHint() const override;
    [[nodiscard]] QSize minimumSizeHint() const override { return sizeHint(); }
    [[nodiscard]] QRect segmentRect(int index) const;

  signals:
    void currentChanged(int index);
    // A click picked `index` (the selected option included) or a key moved the selection there;
    // setCurrentIndex() does not emit it.
    void activated(int index);

  protected:
    bool event(QEvent* event) override;
    void paintEvent(QPaintEvent* event) override;
    void mouseMoveEvent(QMouseEvent* event) override;
    void mousePressEvent(QMouseEvent* event) override;
    void leaveEvent(QEvent* event) override;
    void keyPressEvent(QKeyEvent* event) override;

  private:
    [[nodiscard]] QFont segmentFont() const;
    [[nodiscard]] qreal naturalWidth(int index) const;
    [[nodiscard]] QString iconAt(int index) const { return icons_.value(index); }
    [[nodiscard]] bool showsText(int index) const { return !iconOnly_ || iconAt(index).isEmpty(); }
    [[nodiscard]] int segmentAt(const QPoint& position) const;
    void activate(int index);

    QStringList options_;
    QStringList icons_;
    bool iconOnly_ = false;
    int current_ = 0;
    int hovered_ = -1;
    bool expanding_ = false;
    std::optional<int> previewHovered_;
};

} // namespace faifo
