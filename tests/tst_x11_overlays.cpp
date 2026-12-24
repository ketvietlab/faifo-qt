// SPDX-License-Identifier: MPL-2.0
// What the X server shows of a dialog and a toast above a native child window. Reads the
// screen, so it needs an X server whose root window can be read (Xvfb, not XWayland).
#include "FaifoButton.h"
#include "FaifoDialog.h"
#include "FaifoToast.h"

#include <QPainter>
#include <QRasterWindow>
#include <QScreen>
#include <QTest>
#include <QVBoxLayout>

using namespace faifo;

namespace {

const QColor kContent(40, 90, 220);

class Content : public QRasterWindow {
  protected:
    void paintEvent(QPaintEvent*) override {
        QPainter(this).fillRect(QRect(QPoint(), size()), kContent);
    }
};

// A window covered by a native child, as a chat view or web view covers one.
class Host : public QWidget {
  public:
    explicit Host(const bool translucent) {
        setAttribute(Qt::WA_TranslucentBackground, translucent);
        setWindowFlag(Qt::FramelessWindowHint);
        setGeometry(100, 80, 800, 600);
        auto* layout = new QVBoxLayout(this);
        layout->setContentsMargins(0, 0, 0, 0);
        layout->addWidget(QWidget::createWindowContainer(new Content, this));
    }
};

QImage shown(const QWidget& window, const QRect& area) {
    return window.screen()
        ->grabWindow(window.winId(), area.x(), area.y(), area.width(), area.height())
        .toImage()
        .convertToFormat(QImage::Format_RGB32);
}

QImage painted(QWidget& widget) {
    return widget.grab().toImage().convertToFormat(QImage::Format_RGB32);
}

} // namespace

class X11OverlaysTest : public QObject {
    Q_OBJECT

  private slots:
    void initTestCase() {
        if (QGuiApplication::platformName() != QStringLiteral("xcb"))
            QSKIP("needs an X server");
    }

    void dialogsShow_data() { windows(); }
    void dialogsShow() {
        QFETCH(const bool, translucent);
        Host window(translucent);
        open(window);
        if (QTest::currentTestFailed())
            return;
        Dialog dialog(QStringLiteral("Rename"), &window);
        dialog.setBody(new QWidget);
        dialog.addButton(QStringLiteral("Apply"), ButtonVariant::Primary);
        dialog.open();
        QVERIFY(dialog.testAttribute(Qt::WA_NativeWindow));
        QTRY_COMPARE(shown(window, window.rect()), painted(dialog));
        // The backdrop dims what the native child shows; it is not black or blank.
        const QColor behind = shown(window, QRect(20, 20, 1, 1)).pixelColor(0, 0);
        QVERIFY2(behind.blue() > 100 && behind.blue() > 2 * behind.red(),
                 qPrintable(behind.name()));
    }

    void toastsShow_data() { windows(); }
    void toastsShow() {
        QFETCH(const bool, translucent);
        Host window(translucent);
        open(window);
        if (QTest::currentTestFailed())
            return;
        Toast toast(QStringLiteral("Branch renamed"), &window, ToastTone::Neutral);
        toast.popup(0); // stays until the test ends
        QVERIFY(toast.testAttribute(Qt::WA_NativeWindow));
        QTRY_COMPARE(shown(window, toast.geometry()), painted(toast));
        QVERIFY(painted(toast).pixelColor(toast.rect().center()) != kContent);
        // Outside the rounded card the native child shows through.
        const QColor corner = shown(window, toast.geometry()).pixelColor(0, 0);
        QVERIFY2(qAbs(corner.blue() - kContent.blue()) < 12 &&
                     qAbs(corner.red() - kContent.red()) < 12,
                 qPrintable(corner.name()));
    }

  private:
    static void windows() {
        QTest::addColumn<bool>("translucent");
        QTest::newRow("opaque window") << false;
        QTest::newRow("translucent window") << true;
    }

    static void open(Host& window) {
        window.show();
        QVERIFY(QTest::qWaitForWindowExposed(&window));
        QTRY_COMPARE(shown(window, QRect(20, 20, 1, 1)).pixelColor(0, 0), kContent);
    }
};

QTEST_MAIN(X11OverlaysTest)
#include "tst_x11_overlays.moc"
