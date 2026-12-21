// SPDX-License-Identifier: MPL-2.0
#pragma once

#include "FaifoConversationRecipes.h"

#include <QElapsedTimer>
#include <QHash>
#include <QObject>
#include <QPointer>
#include <QTimer>
#include <QWidget>

#include <functional>

namespace faifo {

// The one clock every looping Widgets animation steps on, as FaifoTheme.animationClock is for
// Qt Quick: about 60 steps a second (`intervalMs`), so a working conversation's spinner turns
// a few degrees a step. At 20 steps a spinner moved 14 degrees at a time and visibly jerked.
// Each widget used to run its own timer and repaint itself whole; now a step repaints only
// what moves, from frames drawn once, which keeps 60 steps cheap.
//
// The timer runs only while a widget subscribes. A step skips widgets that cannot be seen
// (hidden, or in a window that is minimized or not exposed), and calls the rest one after
// another so their repaints are flushed together.
class AnimationClock final : public QObject {
    Q_OBJECT
  public:
    static constexpr int intervalMs = animationStepMs;

    static AnimationClock& instance();

    // Milliseconds since the clock was created: one phase for every animation, so spinners
    // turn together.
    [[nodiscard]] qint64 elapsed() const { return elapsed_.elapsed(); }
    // Animation time: the steps taken times `intervalMs`. Draw a looping animation from this
    // rather than from elapsed(), so every step moves it by one interval exactly: a step that
    // comes a little early or late neither repeats a frame nor skips one.
    [[nodiscard]] qint64 steppedMs() const { return stepCount_ * intervalMs; }

    // Calls `step` on every tick while `widget` is subscribed and can be seen. Subscribing
    // again replaces the step; a destroyed widget is dropped.
    void subscribe(QWidget* widget, std::function<void()> step);
    void unsubscribe(QWidget* widget);

    [[nodiscard]] bool isRunning() const { return timer_.isActive(); }
    [[nodiscard]] qsizetype subscriberCount() const { return steps_.size(); }
    // Whether `widget` is drawn on screen now; a step for one that is not is skipped.
    [[nodiscard]] static bool canBeSeen(const QWidget* widget);

    // Runs one step at once, for tests.
    void stepForTest() { step(); }

  private:
    AnimationClock();
    void step();

    QTimer timer_;
    QElapsedTimer elapsed_;
    qint64 stepCount_ = 0;
    QHash<QWidget*, std::function<void()>> steps_;
};

} // namespace faifo
