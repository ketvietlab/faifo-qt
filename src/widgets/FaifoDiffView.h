// SPDX-License-Identifier: MPL-2.0
#pragma once

#include "FaifoSurfaceRecipes.h"

#include <QWidget>

namespace faifo {

struct DiffLine {
    enum class Kind { Context, Add, Remove, Hunk };
    Kind kind = Kind::Context;
    int number = 0; // the new file's line, or the old file's for removed lines; 0 hides it
    QString text;
};

// Unified diff lines (`.diff-lines`): `@@` hunk headers on the accent tint, then numbered
// lines with their sign on the added or removed tint. Lines do not wrap; put the view in a
// scroll area for long lines. Colours and metrics come from faifo::diffRecipe; with a language
// set, the code takes faifo::syntaxRecipe colours over the line tints.
class DiffView final : public QWidget {
    Q_OBJECT
  public:
    explicit DiffView(QWidget* parent = nullptr);

    [[nodiscard]] QList<DiffLine> lines() const { return lines_; }
    void setLines(const QList<DiffLine>& lines);
    // A fence language ("cpp", "ts", "py", ...) colours the code; empty or unknown leaves it plain.
    // Block comments carry from line to line within a hunk.
    [[nodiscard]] QString language() const { return language_; }
    void setLanguage(const QString& language);
    // Parses `git diff` output (hunks onward; file headers are skipped).
    [[nodiscard]] static QList<DiffLine> parseUnified(const QString& diff);

    [[nodiscard]] QSize sizeHint() const override;

  protected:
    void paintEvent(QPaintEvent* event) override;

  private:
    [[nodiscard]] QFont monoFont() const;
    [[nodiscard]] qreal rowHeight(const DiffLine& line) const;

    QList<DiffLine> lines_;
    QString language_;
};

} // namespace faifo
