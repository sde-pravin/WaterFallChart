#pragma once
#include <QObject>
#include <QTimer>
#include "BearingLine.h"

class BearingManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QList<QObject*> lines READ lines NOTIFY linesChanged)

public:
    explicit BearingManager(QObject* parent = nullptr);

    QList<QObject*> lines() const { return m_lines; }

    Q_INVOKABLE void startSimulation();
    Q_INVOKABLE void stopSimulation();
    Q_INVOKABLE void toggleSelection(const QString& label);

    Q_INVOKABLE void startLiveFeed(); // renamed
    Q_INVOKABLE void stopLiveFeed();

signals:
    void linesChanged();

private slots:
    void addLiveBearingDot();

private:
    QList<QObject*> m_lines;
    QTimer m_timer;
    qreal m_maxTime = 60.0;  // visible seconds
};
