// SPDX-License-Identifier: MPL-2.0
// Chat extras: the recipes and the Qt Widgets controls for the usage popover and meters,
// attachment chips, suggestions, question cards, activity groups and galleries.
#include "FaifoActivityGroup.h"
#include "FaifoActivityRow.h"
#include "FaifoAppearance.h"
#include "FaifoAttachmentChip.h"
#include "FaifoButton.h"
#include "FaifoComposer.h"
#include "FaifoGallery.h"
#include "FaifoHoverCard.h"
#include "FaifoMarkdownView.h"
#include "FaifoMeter.h"
#include "FaifoPopover.h"
#include "FaifoQuestionCard.h"
#include "FaifoStyle.h"
#include "FaifoSuggestion.h"

#include <QAbstractButton>
#include <QApplication>
#include <QBoxLayout>
#include <QLabel>
#include <QPushButton>
#include <QScrollArea>
#include <QScrollBar>
#include <QSignalSpy>
#include <QTest>

using namespace faifo;

namespace {

// Whether the open card shows all its content without scrolling, or scrolls to the end of it.
enum class CardFit { Whole, Scrolls };

// Empty when the card is laid out as expected, otherwise what is wrong.
QString hoverCardProblem(const HoverCard& card, CardFit expected) {
    QCoreApplication::processEvents();
    const auto* area = card.findChild<QScrollArea*>();
    const QWidget* content = area->widget();
    const QScrollBar* bar = area->verticalScrollBar();
    const int viewport = area->viewport()->height();
    int bottom = 0;
    for (const QWidget* part :
         content->findChildren<QWidget*>(QString(), Qt::FindDirectChildrenOnly)) {
        if (!part->isVisible())
            continue;
        const int wanted = part->heightForWidth(part->width());
        if (part->height() != wanted)
            return QStringLiteral("%1 is %2 high instead of %3")
                .arg(QLatin1String(part->metaObject()->className()))
                .arg(part->height())
                .arg(wanted);
        bottom = part->geometry().bottom() + 1;
    }
    if (content->height() != bottom)
        return QStringLiteral("the content is %1 high and its parts end at %2")
            .arg(content->height())
            .arg(bottom);
    if (expected == CardFit::Whole) {
        if (bar->isVisible())
            return QStringLiteral("a scroll bar shows");
        if (viewport != bottom)
            return QStringLiteral("%1 of %2 pixels show").arg(viewport).arg(bottom);
        return {};
    }
    if (!bar->isVisible())
        return QStringLiteral("no scroll bar shows");
    if (bar->maximum() <= 0 || bar->maximum() + viewport != bottom)
        return QStringLiteral("scrolling ends at %1 of %2")
            .arg(bar->maximum() + viewport)
            .arg(bottom);
    return {};
}

} // namespace

class ChatTest final : public QObject {
    Q_OBJECT
  private slots:
    void init() {
        Appearance::instance().setMode(Appearance::Mode::Light);
        Appearance::instance().setZoom(1.0);
    }

    void recipesFollowTheKetPlusMock() {
        const PopoverRecipe popover = popoverRecipe(Theme::Light);
        QCOMPARE(popover.width, 340.0);
        QCOMPARE(popover.padding, 18.0);
        QCOMPARE(popover.border, Tokens::color(u"border-default", Theme::Light));
        QCOMPARE(meterRecipe(true, 0.3, Theme::Light).trackHeight, 4.0);
        QCOMPARE(meterRecipe(false, 0.3, Theme::Light).trackHeight, 6.0);
        QCOMPARE(meterRecipe(false, 0.3, Theme::Light).fill,
                 Tokens::color(u"accent", Theme::Light));
        QCOMPARE(meterRecipe(false, 0.85, Theme::Light).fill,
                 Tokens::color(u"warning", Theme::Light));
        QCOMPARE(meterRecipe(false, 0.96, Theme::Light).fill,
                 Tokens::color(u"danger", Theme::Light));
        QCOMPARE(meterRecipe(true, 0, Theme::Light).label,
                 Tokens::color(u"text-secondary", Theme::Light));
        QCOMPARE(attachmentChipRecipe(false, Theme::Light).background,
                 Tokens::color(u"accent-subtle", Theme::Light));
        QCOMPARE(attachmentChipRecipe(true, Theme::Light).remove,
                 Tokens::color(u"accent-text", Theme::Light));
        const InteractionState hovered{true, false, true, false};
        QCOMPARE(suggestionRecipe(hovered, Theme::Light).border,
                 Tokens::color(u"accent-border", Theme::Light));
        QCOMPARE(suggestionRecipe({}, Theme::Light).border,
                 Tokens::color(u"panel-border", Theme::Light));
        QCOMPARE(questionCardRecipe(Theme::Light).padding, 17.0);
        QCOMPARE(activityGroupRecipe({}, Theme::Light).height, 36.0);
        QCOMPARE(activityGroupRecipe(hovered, Theme::Light).background,
                 Tokens::color(u"surface-hover", Theme::Light));
        QCOMPARE(galleryRecipe(false, Theme::Light).tileSize, 88.0);
        QCOMPARE(galleryRecipe(true, Theme::Light).border,
                 Tokens::color(u"accent-border", Theme::Light));
    }

    void popoversOpenAboveTheirAnchorAndClose() {
        QWidget window;
        window.resize(800, 600);
        auto* anchor = new QPushButton(QStringLiteral("Usage"), &window);
        anchor->setGeometry(600, 500, 40, 30);
        window.show();
        QVERIFY(QTest::qWaitForWindowExposed(&window));
        Popover popover(QStringLiteral("Context & limits"));
        popover.addNote(QStringLiteral("Claude · Opus"));
        popover.addDivider();
        popover.addHeading(QStringLiteral("Account limits"));
        popover.addFooterWidget(new Button(QStringLiteral("Compact session")));
        QSignalSpy closed(&popover, &Popover::closed);
        popover.openAbove(anchor);
        QVERIFY(popover.isVisible());
        QCOMPARE(popover.parentWidget(), &window);
        const QRect surface = popover.geometry().marginsRemoved(popover.shadowMargins());
        QCOMPARE(surface.width(), 340);
        QCOMPARE(surface.right(), anchor->geometry().right());
        QCOMPARE(surface.bottom() + 1 + 12, anchor->geometry().top());
        QTest::keyClick(&popover, Qt::Key_Escape);
        QVERIFY(!popover.isVisible());
        QCOMPARE(closed.count(), 1);
        popover.openAbove(anchor);
        QTest::mouseClick(&window, Qt::LeftButton, {}, QPoint(20, 20));
        QVERIFY(!popover.isVisible());
        popover.openAbove(anchor);
        popover.findChild<IconButton*>()->click();
        QVERIFY(!popover.isVisible());
        QCOMPARE(closed.count(), 3);
    }

    void hoverCardRecipeFollowsTheProfile() {
        const HoverCardRecipe card = hoverCardRecipe(Theme::Light);
        QCOMPARE(card.maxWidth, 560.0);
        QCOMPARE(card.maxHeight, 320.0);
        QCOMPARE(card.padding, 10.0);
        QCOMPARE(card.delayMs, 500);
        QCOMPARE(card.background, Tokens::color(u"panel-bg", Theme::Light));
        QCOMPARE(card.border, Tokens::color(u"border-default", Theme::Light));
        QCOMPARE(card.muted, Tokens::color(u"text-muted", Theme::Light));
        QCOMPARE(hoverCardRecipe(Theme::Dark).background, Tokens::color(u"panel-bg", Theme::Dark));
    }

    void hoverCardsShowTheirPartsAndStayInTheWindow() {
        QWidget window;
        window.resize(800, 600);
        auto* anchor = new QWidget(&window);
        anchor->setGeometry(0, 0, 800, 600);
        window.show();
        QVERIFY(QTest::qWaitForWindowExposed(&window));

        HoverCard card;
        QSignalSpy closed(&card, &HoverCard::closed);
        card.setCode(QStringLiteral("function greet(name: string): string"),
                     QStringLiteral("typescript"));
        card.setMarkdown(QStringLiteral("Greets someone by **name**."));
        QCOMPARE(card.footer(), QString());
        const QSize withoutFooter = card.sizeHint();
        card.setFooter(QStringLiteral("Indexed at 1a2b3c4; the file changed since."));
        QVERIFY(card.sizeHint().height() > withoutFooter.height());

        // Below the target, left-aligned with it, as wide as the content needs.
        const QRect target(100, 100, 40, 18);
        card.showFor(anchor, target);
        QVERIFY(card.isVisible());
        QCOMPARE(card.parentWidget(), &window);
        QCOMPARE(card.target(), target);
        QRect surface = card.geometry().marginsRemoved(card.shadowMargins());
        QCOMPARE(surface.left(), 100);
        QCOMPARE(surface.top(), 118 + 4);
        QVERIFY(surface.width() <= 560);
        QVERIFY(surface.height() <= 320);

        // Above the target near the bottom, and pulled inside the right edge.
        card.showFor(anchor, QRect(780, 580, 20, 18));
        surface = card.geometry().marginsRemoved(card.shadowMargins());
        QCOMPARE(surface.bottom() + 1 + 4, 580);
        QVERIFY(surface.right() <= window.width() - 1);

        // Long content scrolls inside the height limit.
        card.setMarkdown(QStringLiteral("line\n\n").repeated(200));
        card.showFor(anchor, target);
        QCOMPARE(card.geometry().marginsRemoved(card.shadowMargins()).height(), 320);

        QTest::keyClick(anchor, Qt::Key_A);
        QVERIFY(!card.isVisible());
        card.showFor(anchor, target);
        QTest::mouseClick(anchor, Qt::LeftButton, {}, QPoint(700, 20));
        QVERIFY(!card.isVisible());
        card.showFor(anchor, target);
        anchor->hide();
        QVERIFY(!card.isVisible());
        QCOMPARE(closed.count(), 3);

        card.clear();
        QCOMPARE(card.code(), QString());
        QCOMPARE(card.markdown(), QString());
    }

    void hoverCardsFollowZoom() {
        HoverCard card;
        card.setMarkdown(QStringLiteral("word ").repeated(400));
        const int base =
            card.sizeHint().width() - card.shadowMargins().left() - card.shadowMargins().right();
        QCOMPARE(base, 560);
        Appearance::instance().setZoom(1.5);
        const int zoomed =
            card.sizeHint().width() - card.shadowMargins().left() - card.shadowMargins().right();
        QCOMPARE(zoomed, 840);
    }

    void hoverCardsLayOutTheirContent_data() {
        QTest::addColumn<QString>("code");
        QTest::addColumn<QString>("markdown");
        QTest::addColumn<QString>("footer");
        QTest::addColumn<bool>("whole");
        const QString url =
            QStringLiteral("https://example.com/docs/getting-started?from=terminal");
        const QString prose = QStringLiteral("Greets someone by **name**, in the language of "
                                             "the page, and returns the greeting as text. ");
        const QString none;
        QTest::newRow("code and footer") << url << none << QStringLiteral("Click to open") << true;
        QTest::newRow("wrapped code and footer")
            << url + QStringLiteral("/section").repeated(20) << none
            << QStringLiteral("This address does not open from here because it is not a web link.")
            << true;
        QTest::newRow("code") << url << none << none << true;
        QTest::newRow("markdown") << none << prose.repeated(3) << none << true;
        QTest::newRow("every part")
            << url << prose.repeated(3) << QStringLiteral("Indexed") << true;
        QTest::newRow("tall code")
            << QStringLiteral("line\n").repeated(60) << none << none << false;
        QTest::newRow("tall markdown") << none << prose.repeated(60) << none << false;
        QTest::newRow("every part, tall")
            << QStringLiteral("line\n").repeated(30) << prose.repeated(30)
            << QStringLiteral("Indexed") << false;
    }

    void hoverCardsLayOutTheirContent() {
        QFETCH(QString, code);
        QFETCH(QString, markdown);
        QFETCH(QString, footer);
        QFETCH(bool, whole);
        const CardFit fit = whole ? CardFit::Whole : CardFit::Scrolls;
        QWidget window;
        window.resize(1200, 900);
        window.show();
        QVERIFY(QTest::qWaitForWindowExposed(&window));

        const auto fill = [&](HoverCard& card) {
            card.setCode(code);
            card.setMarkdown(markdown);
            card.setFooter(footer);
        };
        const QRect target(100, 100, 40, 18);
        HoverCard card;
        fill(card);
        card.showFor(&window, target);
        QCOMPARE(hoverCardProblem(card, fit), QString());
        const QSize first = card.size();

        // Zooming the open card in and out again.
        for (const qreal zoom : {1.5, 0.8, 1.0}) {
            Appearance::instance().setZoom(zoom);
            QCOMPARE(hoverCardProblem(card, fit), QString());
        }
        QCOMPARE(card.size(), first);

        // Shown again after longer and after shorter content of each kind, closed in between or
        // still open.
        const QString tall = QStringLiteral("line\n\n").repeated(200);
        for (const bool close : {true, false}) {
            for (const QString& other : {tall, QStringLiteral("x")}) {
                const CardFit otherFit = other == tall ? CardFit::Scrolls : CardFit::Whole;
                for (const bool asCode : {true, false}) {
                    if (close)
                        card.dismiss();
                    card.clear();
                    asCode ? card.setCode(other) : card.setMarkdown(other);
                    card.showFor(&window, target);
                    QCOMPARE(hoverCardProblem(card, otherFit), QString());
                    if (close)
                        card.dismiss();
                    card.clear();
                    fill(card);
                    card.showFor(&window, target);
                    QCOMPARE(hoverCardProblem(card, fit), QString());
                    QCOMPARE(card.size(), first);
                }
            }
        }
    }

    void openHoverCardsFollowNewContent() {
        QWidget window;
        window.resize(1200, 900);
        window.show();
        QVERIFY(QTest::qWaitForWindowExposed(&window));
        HoverCard card;
        card.setMarkdown(QStringLiteral("Short."));
        card.showFor(&window, QRect(100, 100, 40, 18));
        QCOMPARE(hoverCardProblem(card, CardFit::Whole), QString());
        card.setMarkdown(QStringLiteral("line\n\n").repeated(200));
        QCOMPARE(hoverCardProblem(card, CardFit::Scrolls), QString());
        card.setMarkdown(QStringLiteral("Short."));
        QCOMPARE(hoverCardProblem(card, CardFit::Whole), QString());
    }

    void metersHideTheTrackWithoutAFraction() {
        Meter meter(QStringLiteral("Weekly usage"));
        meter.setValueText(QStringLiteral("32%"));
        const int plain = meter.heightForWidth(300);
        meter.setFraction(0.32);
        QCOMPARE(meter.heightForWidth(300), plain + 8 + 6 + 4);
        meter.setCompact(true);
        QCOMPARE(meter.heightForWidth(300), plain + 8 + 4 + 4);
        meter.setCaption(QStringLiteral("Resets Monday"));
        QVERIFY(meter.heightForWidth(300) > plain + 16);
        meter.setFraction(3);
        QCOMPARE(meter.fraction(), 1.0);
        meter.resize(300, meter.heightForWidth(300));
        QVERIFY(!meter.grab().isNull());
    }

    void composersAddAndRemoveAttachments() {
        Composer composer;
        composer.resize(600, composer.sizeHint().height());
        composer.show();
        QSignalSpy removed(&composer, &Composer::attachmentRemoved);
        const int before = composer.sizeHint().height();
        composer.addAttachment(QStringLiteral("design-notes.md"));
        AttachmentChip* image =
            composer.addAttachment(QStringLiteral("shot.png"), QStringLiteral("image"));
        QCOMPARE(composer.attachments(),
                 QStringList({QStringLiteral("design-notes.md"), QStringLiteral("shot.png")}));
        QVERIFY(composer.sizeHint().height() > before);
        QCOMPARE(image->sizeHint().height(), 20);
        image->resize(image->sizeHint());
        QTest::mouseClick(image, Qt::LeftButton, {}, image->removeRect().center());
        QCOMPARE(removed.count(), 1);
        QCOMPARE(removed.first().at(0).toInt(), 1);
        QCOMPARE(removed.first().at(1).toString(), QStringLiteral("shot.png"));
        auto* notes = composer.findChildren<AttachmentChip*>().constFirst();
        notes->setFocus();
        QTest::keyClick(notes, Qt::Key_Delete);
        QCOMPARE(removed.count(), 2);
        QVERIFY(composer.attachments().isEmpty());
    }

    void longAttachmentNamesElideAtTheMaxWidth() {
        AttachmentChip chip(QString(200, QLatin1Char('a')));
        QCOMPARE(chip.sizeHint().width(), 220);
    }

    void suggestionsAndQuestionCardsLayOut() {
        Suggestion suggestion(QStringLiteral("Review the open pull request"),
                              QStringLiteral("Summarise risky changes first"),
                              QStringLiteral("branch"));
        QSignalSpy clicked(&suggestion, &QAbstractButton::clicked);
        suggestion.resize(490, suggestion.sizeHint().height());
        QVERIFY(suggestion.sizeHint().height() >= 2 * 11 + 17);
        QTest::mouseClick(&suggestion, Qt::LeftButton);
        QCOMPARE(clicked.count(), 1);
        QVERIFY(!suggestion.grab().isNull());

        QuestionCard card(QStringLiteral("How much detail should each status show?"));
        card.setStep(QStringLiteral("1 / 2"));
        card.body()->addWidget(new QLabel(QStringLiteral("answer")));
        card.footer()->addWidget(new Button(QStringLiteral("Next")));
        card.resize(620, card.sizeHint().height());
        QCOMPARE(card.step(), QStringLiteral("1 / 2"));
        QCOMPARE(card.layout()->contentsMargins().left(), 18); // padding plus the border
        QVERIFY(!card.grab().isNull());
    }

    void activityGroupsToggleTheirRows() {
        ActivityGroup group(QStringLiteral("Explored 4 files"));
        auto* row = new ActivityRow(QStringLiteral("Read file"), QStringLiteral("file"));
        group.addRow(row);
        group.show();
        QVERIFY(!row->isVisible());
        QSignalSpy toggled(&group, &ActivityGroup::toggled);
        group.summary()->click();
        QVERIFY(group.isExpanded());
        QVERIFY(row->isVisible());
        QCOMPARE(toggled.count(), 1);
        QCOMPARE(group.summary()->sizeHint().height(), 36);
        group.setExpanded(false);
        QVERIFY(!row->isVisible());
    }

    void galleriesLimitAndExpand() {
        Gallery gallery;
        QList<GalleryImage> images;
        for (int i = 0; i < 5; ++i) {
            QPixmap pixmap(40, 30);
            pixmap.fill(Qt::gray);
            images.append({pixmap, QStringLiteral("shot-%1.png").arg(i)});
        }
        gallery.setImages(images);
        gallery.setMaxVisible(3);
        QCOMPARE(gallery.tiles().size(), 4); // three thumbnails and +2
        QSignalSpy activated(&gallery, &Gallery::activated);
        gallery.resize(620, gallery.heightForWidth(620));
        qobject_cast<QAbstractButton*>(gallery.tiles().at(1))->click();
        QCOMPARE(activated.count(), 1);
        QCOMPARE(activated.first().first().toInt(), 1);
        qobject_cast<QAbstractButton*>(gallery.tiles().last())->click();
        QVERIFY(gallery.isExpanded());
        QCOMPARE(gallery.tiles().size(), 5);
        // Five 92 px tiles (88 plus the ring) with 8 px gaps fit one row of 620 px.
        QVERIFY(gallery.heightForWidth(620) < gallery.heightForWidth(200));
        QVERIFY(!gallery.grab().isNull());
    }
};

int main(int argc, char** argv) {
    QApplication application(argc, argv);
    Style::install(application);
    ChatTest test;
    return QTest::qExec(&test, argc, argv);
}

#include "tst_chat.moc"
