// SPDX-License-Identifier: MPL-2.0
// Surfaces: the recipes and the Qt Widgets command palette, file rows, changed files, diff
// view, background tasks, update cards, theme cards and accent swatch.
#include "FaifoAppearance.h"
#include "FaifoButton.h"
#include "FaifoChangedFiles.h"
#include "FaifoCommandPalette.h"
#include "FaifoDiffView.h"
#include "FaifoFileRow.h"
#include "FaifoIcons.h"
#include "FaifoProfile.h"
#include "FaifoSyntax.h"
#include "FaifoTaskBar.h"
#include "FaifoThemeCard.h"
#include "FaifoUpdateCard.h"

#include <QApplication>
#include <QButtonGroup>
#include <QDir>
#include <QImage>
#include <QLineEdit>
#include <QPainter>
#include <QProgressBar>
#include <QScopeGuard>
#include <QSet>
#include <QSignalSpy>
#include <QTest>

using namespace faifo;

namespace {

QList<CommandGroup> sampleGroups() {
    return {{QStringLiteral("Files"),
             {{QStringLiteral("rail"), QStringLiteral("NavigationRail.qml"), {}, {}},
              {QStringLiteral("readme"), QStringLiteral("README.md"), {}, {}}}},
            {QStringLiteral("Commands"),
             {{QStringLiteral("theme"), QStringLiteral("Toggle dark theme"), {}, {}}}}};
}

} // namespace

class SurfacesTest final : public QObject {
    Q_OBJECT
  private slots:
    void init() {
        Appearance::instance().setMode(Appearance::Mode::Light);
        Appearance::instance().setZoom(1.0);
    }

    void recipesFollowTheKetPlusMock() {
        const Theme light = Theme::Light;
        QCOMPARE(commandPaletteRecipe(light).width, 640.0);
        QCOMPARE(commandPaletteRecipe(light).top, 120.0);
        QCOMPARE(commandResultRecipe(true, light).background,
                 Tokens::color(u"accent-subtle", light));
        QCOMPARE(commandResultRecipe(false, light).background.alpha(), 0);
        QCOMPARE(fileRowRecipe(false, {}, light).height, 29.0);
        QCOMPARE(fileRowRecipe(false, {}, light).folderHeight, 29.0);
        // Depths step evenly by a chevron and its gap, from the row's padding.
        const FileRowRecipe row = fileRowRecipe(false, {}, light);
        QCOMPARE(row.indentStart, row.paddingInline);
        QCOMPARE(row.indentStep, row.chevronSize + row.folderSpacing);
        QCOMPARE(row.spacing, row.folderSpacing);
        QCOMPARE(fileRowRecipe(true, {}, light).background, Tokens::color(u"accent-subtle", light));
        QCOMPARE(diffRecipe(light).lineHeight, 25.0);
        QCOMPARE(taskRowRecipe(TaskStatus::Failed, false, light).status,
                 Tokens::color(u"danger", light));
        QCOMPARE(taskRowRecipe(TaskStatus::Completed, false, light).status,
                 Tokens::color(u"success", light));
        QCOMPARE(taskRowRecipe(TaskStatus::Running, true, light).border,
                 Tokens::color(u"border-strong", light));
        QCOMPARE(taskRowRecipe(TaskStatus::Running, false, light).minHeight, 34.0);
        QCOMPARE(updateCardRecipe(true, light).border, Tokens::color(u"success-border", light));
        QCOMPARE(updateCardRecipe(false, light).border, Tokens::color(u"panel-border", light));
        QCOMPARE(updateCardRecipe(false, light).headerColumnGap, 10.0);
        // A theme card draws its miniature in the previewed theme, its frame in the current one.
        const ThemeCardRecipe dark = themeCardRecipe(false, Theme::Dark, {}, light);
        QCOMPARE(dark.miniBackground, Tokens::color(u"panel-bg", Theme::Dark));
        QCOMPARE(dark.background, Tokens::color(u"panel-bg", light));
        QCOMPARE(themeCardRecipe(true, light, {}, light).ring, Tokens::color(u"accent", light));
        QCOMPARE(themeCardRecipe(false, light, {}, light).ring.alpha(), 0);
        QCOMPARE(accentSwatchRecipe(light).borderWidth, 3.0);
    }

    void commandPaletteNavigatesAndActivates() {
        QWidget window;
        window.resize(900, 700);
        QLineEdit before(&window);
        window.show();
        QVERIFY(QTest::qWaitForWindowExposed(&window));
        before.setFocus();
        CommandPalette palette(&before);
        palette.setGroups(sampleGroups());
        QSignalSpy activated(&palette, &CommandPalette::activated);
        QSignalSpy closed(&palette, &CommandPalette::closed);
        palette.open();
        QVERIFY(palette.isVisible());
        QCOMPARE(palette.geometry(), window.rect());
        QCOMPARE(palette.panel()->width(), 640);
        QCOMPARE(palette.panel()->y(), 120);
        QTRY_VERIFY(palette.searchField()->hasFocus());
        QCOMPARE(palette.highlightedIndex(), 0);
        QTest::keyClick(palette.searchField(), Qt::Key_Up); // wraps to the last item
        QCOMPARE(palette.highlightedIndex(), 2);
        QTest::keyClick(palette.searchField(), Qt::Key_Down);
        QTest::keyClick(palette.searchField(), Qt::Key_Down);
        QCOMPARE(palette.highlightedIndex(), 1);
        QTest::keyClick(palette.searchField(), Qt::Key_Return);
        QCOMPARE(activated.count(), 1);
        QCOMPARE(activated.at(0).at(0).value<CommandItem>().id, QStringLiteral("readme"));
        QVERIFY(!palette.isVisible());
        QCOMPARE(closed.count(), 1);
        QTRY_VERIFY(before.hasFocus()); // focus returns to where it was
    }

    void commandPaletteSearchIconSurvivesConsumerStyle() {
        const auto restoreStyle =
            qScopeGuard([previous = qApp->styleSheet()] { qApp->setStyleSheet(previous); });
        qApp->setStyleSheet(QStringLiteral(
            "QLineEdit, QLineEdit:focus, QLineEdit:disabled {"
            "background: #ee00ee; border: 2px solid black; padding: 0 12px; min-height: 40px; }"));
        QWidget window;
        window.resize(420, 520);
        window.show();
        QVERIFY(QTest::qWaitForWindowExposed(&window));
        CommandPalette palette(&window);
        palette.setGroups(sampleGroups());
        palette.open();
        auto* field = palette.searchField();
        QTRY_VERIFY(field->hasFocus());
        QSignalSpy query(&palette, &CommandPalette::queryChanged);
        auto& appearance = Appearance::instance();
        const QString capture = qEnvironmentVariable("FAIFOQT_PALETTE_CAPTURE_DIR");
        for (const auto mode :
             {Appearance::Mode::Light, Appearance::Mode::Dark, Appearance::Mode::System}) {
            appearance.setMode(mode);
            for (const qreal zoom : {0.875, 1.0, 1.125, 1.25, 1.5}) {
                appearance.setZoom(zoom);
                field->setEnabled(true);
                field->setFocus();
                QTRY_VERIFY(field->hasFocus());
                field->clear();
                for (const QString& state : {QStringLiteral("empty"), QStringLiteral("query"),
                                             QStringLiteral("disabled")}) {
                    if (state == QStringLiteral("query"))
                        QTest::keyClicks(field, "abc");
                    if (state == QStringLiteral("disabled"))
                        field->setEnabled(false);
                    const auto r = commandPaletteRecipe(appearance.theme());
                    const int inset = qRound(appearance.scaled(r.searchPaddingInline));
                    const int box = qRound(appearance.scaled(r.searchIconSize));
                    const auto image = palette.grab().toImage();
                    if (!capture.isEmpty() && (zoom == 0.875 || zoom == 1.5)) {
                        const auto name = QStringLiteral("%1-%2-%3.png")
                                              .arg(int(mode))
                                              .arg(qRound(zoom * 100))
                                              .arg(state);
                        QVERIFY(image.save(QDir(capture).filePath(name)));
                    }
                    const QPoint origin = field->mapTo(&palette, QPoint{});
                    const QRect icon(origin.x() + inset, origin.y() + (field->height() - box) / 2,
                                     box, box);
                    const qreal dpr = image.devicePixelRatio();
                    const auto pixel = [&image, dpr](const QPoint& position) {
                        return image.pixelColor(qRound(position.x() * dpr),
                                                qRound(position.y() * dpr));
                    };
                    QCOMPARE(pixel({origin.x() + inset / 2, icon.center().y()}), r.background);
                    // Thin strokes at small zooms are anti-aliased: compare the composited
                    // kit glyph, not a pixel that has the exact unblended foreground color.
                    QImage expected(image.size(), QImage::Format_ARGB32_Premultiplied);
                    expected.setDevicePixelRatio(dpr);
                    expected.fill(r.background);
                    const QPoint divider(origin.x() + inset, origin.y() + field->height() - 1);
                    {
                        QPainter painter(&expected);
                        painter.fillRect(QRect(divider, QSize(1, 1)), r.rule);
                        painter.drawPixmap(icon.topLeft(),
                                           Icons::pixmap(u"search", box, dpr, r.searchIcon));
                    }
                    int iconPixels = 0;
                    for (int y = icon.top(); y <= icon.bottom(); ++y) {
                        for (int x = icon.left(); x <= icon.right(); ++x) {
                            const auto ink = expected.pixelColor(qRound(x * dpr), qRound(y * dpr));
                            QCOMPARE(pixel({x, y}), ink);
                            if (ink != r.background)
                                ++iconPixels;
                        }
                    }
                    QVERIFY2(iconPixels > 0, "The expected search glyph has no rendered ink");
                    const auto textRect = field->inputMethodQuery(Qt::ImCursorRectangle).toRect();
                    const int textInset = inset + box + qRound(appearance.scaled(r.searchGap));
                    QCOMPARE(field->textMargins().left(), textInset);
                    QVERIFY(textRect.left() >= inset + box);
                    QCOMPARE(pixel(divider), expected.pixelColor(qRound(divider.x() * dpr),
                                                                 qRound(divider.y() * dpr)));
                }
            }
        }
        QCOMPARE(query.count(), 59); // 15 typed queries plus the 14 intervening clears.
        field->setEnabled(true);
        QTest::keyClick(field, Qt::Key_Escape);
        QVERIFY(!palette.isVisible());
    }

    void commandPaletteFiltersThroughTheApp() {
        QWidget window;
        window.resize(900, 360); // too short for the whole list
        window.show();
        QVERIFY(QTest::qWaitForWindowExposed(&window));
        CommandPalette palette(&window);
        palette.setGroups(sampleGroups());
        palette.open();
        QVERIFY(palette.panel()->geometry().bottom() <= window.height() - 25);
        QSignalSpy query(&palette, &CommandPalette::queryChanged);
        QTest::keyClicks(palette.searchField(), QStringLiteral("zz"));
        QCOMPARE(query.count(), 2);
        QCOMPARE(palette.query(), QStringLiteral("zz"));
        palette.setGroups({});
        QSignalSpy activated(&palette, &CommandPalette::activated);
        QTest::keyClick(palette.searchField(), Qt::Key_Return); // nothing to activate
        QCOMPARE(activated.count(), 0);
        QTest::keyClick(palette.searchField(), Qt::Key_Escape);
        QVERIFY(!palette.isVisible());
    }

    void fileRowsIndentAndFold() {
        FileRow root(QStringLiteral("README.md"));
        FileRow nested(QStringLiteral("Composer.qml"), FileRow::Kind::File, 2);
        FileRow folder(QStringLiteral("src"), FileRow::Kind::Folder);
        QCOMPARE(root.indent(), 12.0);
        QCOMPARE(nested.indent(), fileRowRecipe(false, {}, Theme::Light).indentStart +
                                      2 * fileRowRecipe(false, {}, Theme::Light).indentStep);
        QVERIFY(!root.isCheckable());
        QVERIFY(folder.isCheckable());
        QCOMPARE(root.sizeHint().height(), 29);
        QCOMPARE(folder.sizeHint().height(), 29);
        FileRow first(QStringLiteral("a"), FileRow::Kind::File, 1);
        QCOMPARE(first.indent() - root.indent(), nested.indent() - first.indent());
        // A name-only folder (an explorer's workspace root) keeps its indent and fold.
        const FileRowRecipe recipe = fileRowRecipe(false, {}, Theme::Light);
        const int withIcons = folder.sizeHint().width();
        QVERIFY(folder.iconsVisible());
        folder.setIconsVisible(false);
        QCOMPARE(
            withIcons - folder.sizeHint().width(),
            qRound(recipe.chevronSize + recipe.folderSpacing + recipe.iconSize + recipe.spacing));
        QVERIFY(folder.isCheckable());
        QCOMPARE(folder.indent(), 12.0);
        Appearance::instance().setZoom(1.25);
        QCOMPARE(root.sizeHint().height(), 36);
        root.setStatus(QStringLiteral("M"));
        QCOMPARE(root.accessibleDescription(), QStringLiteral("M"));
    }

    void changedFilesTotalAndActivate() {
        ChangedFiles files;
        QCOMPARE(files.title(), QStringLiteral("0 files changed"));
        files.addFile(QStringLiteral("NavigationRail.qml"), QStringLiteral("src"), 2, 2);
        QCOMPARE(files.title(), QStringLiteral("1 file changed"));
        ChangedFileRow* readme = files.addFile(QStringLiteral("README.md"), {}, 3, 1);
        QCOMPARE(files.title(), QStringLiteral("2 files changed"));
        files.setTitle(QStringLiteral("Changes"));
        QCOMPARE(files.title(), QStringLiteral("Changes"));
        QSignalSpy activated(&files, &ChangedFiles::fileActivated);
        files.resize(500, files.sizeHint().height());
        files.show();
        QVERIFY(QTest::qWaitForWindowExposed(&files));
        QTest::mouseClick(readme, Qt::LeftButton);
        QCOMPARE(activated.count(), 1);
        QCOMPARE(activated.at(0).at(0).toInt(), 1);
        QVERIFY(readme->accessibleDescription().contains(QStringLiteral("3 added")));
    }

    void diffParsesUnifiedHunks() {
        const QList<DiffLine> lines = DiffView::parseUnified(QStringLiteral(
            "diff --git a/x b/x\n--- a/x\n+++ b/x\n@@ -10,3 +10,4 @@ fn\n keep\n-old\n+new\n+more\n"
            "\\ No newline at end of file\n"));
        QCOMPARE(lines.size(), 5);
        QCOMPARE(lines.at(0).kind, DiffLine::Kind::Hunk);
        QCOMPARE(lines.at(1).kind, DiffLine::Kind::Context);
        QCOMPARE(lines.at(1).number, 10);
        QCOMPARE(lines.at(2).kind, DiffLine::Kind::Remove);
        QCOMPARE(lines.at(2).number, 11); // the old file's line
        QCOMPARE(lines.at(3).number, 11); // the new file's line
        QCOMPARE(lines.at(4).text, QStringLiteral("more"));
        DiffView view;
        view.setLines(lines);
        const DiffRecipe r = diffRecipe(Theme::Light);
        // A hunk, then a padded run of four lines.
        QVERIFY(view.sizeHint().height() > qRound(4 * r.lineHeight + 2 * r.paddingBlock));
    }

    void diffTextSizeFollowsCodeUnlessSet() {
        const Profile saved = Profile::current();
        Profile profile = saved;
        profile.codePixels = 14;
        profile.diffPixels = 0;
        Profile::setCurrent(profile);
        QCOMPARE(diffRecipe(Theme::Light).fontPixels, 14.0);
        profile.diffPixels = 13;
        Profile::setCurrent(profile);
        QCOMPARE(diffRecipe(Theme::Light).fontPixels, 13.0);
        Profile::setCurrent(saved);
    }

    void diffColorsCodeInItsLanguage() {
        const SyntaxRecipe syntax = syntaxRecipe(Theme::Light);
        const auto colors = [](DiffView& view) {
            view.resize(view.sizeHint());
            QSet<QRgb> found;
            const QImage image = view.grab().toImage();
            for (int y = 0; y < image.height(); ++y)
                for (int x = 0; x < image.width(); ++x)
                    found.insert(image.pixel(x, y) | 0xff000000u);
            return found;
        };
        // Wide enough that anti-aliasing keeps some pixels at the full keyword colour.
        const QList<DiffLine> lines{
            {DiffLine::Kind::Add, 1, QStringLiteral("return return return return return;")}};
        DiffView plain;
        plain.setLines(lines);
        QVERIFY(!colors(plain).contains(syntax.keyword.rgb() | 0xff000000u));
        DiffView colored;
        colored.setLines(lines);
        colored.setLanguage(QStringLiteral("cpp"));
        QCOMPARE(colored.language(), QStringLiteral("cpp"));
        QVERIFY(colors(colored).contains(syntax.keyword.rgb() | 0xff000000u));
        // An unknown language leaves the code plain.
        colored.setLanguage(QStringLiteral("brainfog"));
        QVERIFY(!colors(colored).contains(syntax.keyword.rgb() | 0xff000000u));
    }

    void taskBarStopsDismissesAndCollapses() {
        TaskBar bar;
        TaskRow* server = bar.addTask(QStringLiteral("npm run dev"));
        TaskRow* tests = bar.addTask(QStringLiteral("ctest"));
        QCOMPARE(bar.toggle()->text(), QStringLiteral("2 background tasks"));
        bar.resize(560, bar.sizeHint().height());
        bar.show();
        QVERIFY(QTest::qWaitForWindowExposed(&bar));
        QVERIFY(server->stopButton()->isVisible());
        QVERIFY(!server->dismissButton()->isVisible());
        QSignalSpy stop(server, &TaskRow::stopRequested);
        QTest::mouseClick(server->stopButton(), Qt::LeftButton);
        QCOMPARE(stop.count(), 1);
        server->setStatus(TaskStatus::Stopping);
        QVERIFY(!server->stopButton()->isEnabled());
        tests->setStatus(TaskStatus::Failed);
        QVERIFY(tests->dismissButton()->isVisible());
        QTest::mouseClick(tests->dismissButton(), Qt::LeftButton);
        QCOMPARE(bar.tasks().size(), 1);
        QCOMPARE(bar.toggle()->text(), QStringLiteral("1 background task"));
        QSignalSpy toggled(&bar, &TaskBar::toggled);
        bar.toggle()->click();
        QVERIFY(!bar.isExpanded());
        QVERIFY(!server->isVisible());
        QCOMPARE(toggled.count(), 1);
    }

    void updateCardShowsSectionsOnDemand() {
        UpdateCard card(QStringLiteral("KetPlus 1.8.0"));
        card.resize(520, card.sizeHint().height());
        card.show();
        QVERIFY(QTest::qWaitForWindowExposed(&card));
        const int bare = card.sizeHint().height();
        QVERIFY(!card.progressBar()->isVisible());
        card.setProgress(44);
        QTRY_VERIFY(card.progressBar()->isVisible());
        QCOMPARE(card.progressBar()->value(), 44);
        card.setProgress(-1);
        QTRY_VERIFY(!card.progressBar()->isVisible());
        QCOMPARE(card.sizeHint().height(), bare);
        auto* restart = new Button(QStringLiteral("Restart now"), ButtonVariant::Primary);
        card.addAction(restart);
        QTRY_VERIFY(restart->isVisible());
        QVERIFY(card.sizeHint().height() > bare);
        QCOMPARE(restart->width(), restart->sizeHint().width()); // actions keep their width
        card.setReady(true);
        QVERIFY(card.isReady());
    }

    void updatePillScalesWithZoom() {
        UpdatePill pill(QStringLiteral("Update available"), QStringLiteral("KetPlus 1.8.0"));
        const int height = pill.sizeHint().height();
        Appearance::instance().setZoom(1.25);
        QVERIFY(pill.sizeHint().height() > height);
        QCOMPARE(pill.accessibleDescription(), QStringLiteral("KetPlus 1.8.0"));
    }

    void themeCardsAreExclusive() {
        QWidget host;
        ThemeCard light(QStringLiteral("Light"), Theme::Light, &host);
        ThemeCard dark(QStringLiteral("Dark"), Theme::Dark, &host);
        QButtonGroup group;
        group.addButton(&light);
        group.addButton(&dark);
        light.setChecked(true);
        dark.click();
        QVERIFY(dark.isChecked());
        QVERIFY(!light.isChecked());
        QCOMPARE(dark.recipe().miniSidebar, Tokens::color(u"sidebar-bg", Theme::Dark));
        QCOMPARE(dark.recipe().border, Tokens::color(u"accent", Theme::Light));
        Appearance::instance().setMode(Appearance::Mode::Dark);
        QCOMPARE(light.recipe().miniSidebar, Tokens::color(u"sidebar-bg", Theme::Light));
        AccentSwatch swatch;
        QCOMPARE(swatch.sizeHint(), QSize(31, 31)); // 29 + the outer ring
    }
};

QTEST_MAIN(SurfacesTest)
#include "tst_surfaces.moc"
