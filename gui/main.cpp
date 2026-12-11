// =============================================================
//  CAP - GUI version (Qt Quick / QML)
//  The classes and the data are in core/cap.h (shared with the console)
// =============================================================

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QIcon>
#include "Backend.h"

int main(int argc, char* argv[])
{
    QGuiApplication app(argc, argv);
    app.setOrganizationName("CAP");
    app.setApplicationName("CAP");
    app.setWindowIcon(QIcon(":/logo_mark.svg"));

    // Loads the data (users, courses, attendance) from the same files as the console
    Backend data;

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("backend", &data);
    engine.load(QUrl("qrc:/qml/Main.qml"));
    if (engine.rootObjects().isEmpty())
    {
        return 1;
    }
    return app.exec();
}
