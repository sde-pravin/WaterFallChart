#include "BearingLineManager.h"
#include <QRandomGenerator>

BearingManager::BearingManager(QObject* parent)
    : QObject(parent)
{
    // Example ships
    auto* ship1 = new BearingLine(this);
    ship1->setLabel("INS Vikramaditya");
    ship1->setCategory("Aircraft Carrier");
    ship1->setColor(QColor("#4FC3F7"));

    auto* ship2 = new BearingLine(this);
    ship2->setLabel("INS Kolkata");
    ship2->setCategory("Destroyer");
    ship2->setColor(QColor("#81C784"));

    auto* ship3 = new BearingLine(this);
    ship3->setLabel("INS Karanj");
    ship3->setCategory("Submarine");
    ship3->setColor(QColor("#FFB74D"));

    m_lines = { ship1, ship2, ship3 };

    connect(&m_timer, &QTimer::timeout, this, &BearingManager::addLiveBearingDot);
}

void BearingManager::startSimulation() {
    if (!m_timer.isActive())
        m_timer.start(5000); // every 1 second
}

void BearingManager::stopSimulation() {
    if (m_timer.isActive())
        m_timer.stop();
}

void BearingManager::toggleSelection(const QString& label) {
    for (auto* obj : m_lines) {
        auto* line = qobject_cast<BearingLine*>(obj);
        if (!line) continue;
        line->setSelected(line->label() == label ? !line->isSelected() : false);
    }
    emit linesChanged();
}

void BearingManager::addLiveBearingDot() {
    for (QObject* obj : m_lines) {
        auto* line = qobject_cast<BearingLine*>(obj);
        if (!line) continue;

        QList<QPointF> updated;
        for (const QPointF& p : line->rawPoints()) {
            QPointF shifted(p.x(), p.y() + 1); // move down
            if (shifted.y() <= m_maxTime)
                updated.append(shifted);
        }

        // Generate new bearing: -180..180
        qreal newBearing = QRandomGenerator::global()->bounded(360.0) - 180.0;
        updated.prepend(QPointF(newBearing, 0)); // newest on top
        line->setPoints(updated);
    }
    emit linesChanged();
}
void BearingManager::startLiveFeed() { startSimulation(); }
void BearingManager::stopLiveFeed() { stopSimulation(); }
