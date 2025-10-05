#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <BearingLineManager.h>
#include <BearingLine.h>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    // // Register the C++ type for QML usage
    // qmlRegisterType<BearingLinesManager>("MyApp", 1, 0, "BearingLinesManager");
    // Register BearingLinesManager for QML
    qmlRegisterType<BearingManager>("MyApp", 1, 0, "BearingLinesManager");


    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() { QCoreApplication::exit(-1); },
        Qt::QueuedConnection);
    engine.loadFromModule("WaterfallComponent", "Main");

    return app.exec();
}
