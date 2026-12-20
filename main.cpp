#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <Windows.h>
#include <QTimer>
#include <QUrl>

#include "Backend/core/app/AppController.h"

int main(int argc, char* argv[])
{
    AllocConsole();
    freopen("CONOUT$", "w", stdout);
    freopen("CONOUT$", "w", stderr);
    QGuiApplication app(argc, argv);

    QQmlApplicationEngine engine;

    AppController appController;
    engine.rootContext()->setContextProperty("app", &appController);

    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/ariaplayer/QmlFile/main.qml")));

    if (engine.rootObjects().isEmpty())
        return -1;

    QTimer::singleShot(200, &appController, &AppController::start);

    return app.exec();
}
