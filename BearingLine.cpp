#include "BearingLine.h"

BearingLine::BearingLine(QObject* parent)
    : QObject(parent)
{
}

void BearingLine::setLabel(const QString& l) {
    if (m_label != l) {
        m_label = l;
        emit labelChanged();
    }
}

void BearingLine::setCategory(const QString& c) {
    if (m_category != c) {
        m_category = c;
        emit categoryChanged();
    }
}

void BearingLine::setColor(const QColor& c) {
    if (m_color != c) {
        m_color = c;
        emit colorChanged();
    }
}

void BearingLine::setSelected(bool sel) {
    if (m_isSelected != sel) {
        m_isSelected = sel;
        emit selectionChanged();
    }
}

QVariantList BearingLine::pointsVariant() const {
    QVariantList list;
    for (const QPointF& p : m_points)
        list.append(QVariant::fromValue(p));
    return list;
}

void BearingLine::addPoint(qreal bearing, qreal time) {
    m_points.prepend(QPointF(bearing, time)); // prepend newest
    emit pointsChanged();
}

void BearingLine::setPoints(const QList<QPointF>& pts) {
    m_points = pts;
    emit pointsChanged();
}
