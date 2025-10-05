#pragma once
#include <QObject>
#include <QColor>
#include <QPointF>
#include <QVariantList>

class BearingLine : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString label READ label WRITE setLabel NOTIFY labelChanged)
    Q_PROPERTY(QString category READ category WRITE setCategory NOTIFY categoryChanged)
    Q_PROPERTY(QColor color READ color WRITE setColor NOTIFY colorChanged)
    Q_PROPERTY(bool isSelected READ isSelected WRITE setSelected NOTIFY selectionChanged)
    Q_PROPERTY(QVariantList points READ pointsVariant NOTIFY pointsChanged)

public:
    explicit BearingLine(QObject* parent = nullptr);

    // Metadata
    QString label() const { return m_label; }
    QString category() const { return m_category; }
    QColor color() const { return m_color; }
    bool isSelected() const { return m_isSelected; }

    void setLabel(const QString& l);
    void setCategory(const QString& c);
    void setColor(const QColor& c);
    void setSelected(bool sel);

    // Points interface
    QVariantList pointsVariant() const;
    void addPoint(qreal bearing, qreal time);
    void setPoints(const QList<QPointF>& pts);
    QList<QPointF> rawPoints() const { return m_points; }

signals:
    void pointsChanged();
    void labelChanged();
    void categoryChanged();
    void colorChanged();
    void selectionChanged();

private:
    QList<QPointF> m_points;
    QString m_label;
    QString m_category;
    QColor m_color;
    bool m_isSelected = false;
};
