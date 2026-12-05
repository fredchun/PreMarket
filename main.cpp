#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>
#include <QIcon>
#include "market.h"
int main(int argc,char **argv){QGuiApplication app(argc,argv);app.setApplicationName("PreMarket");app.setOrganizationName("Fred");app.setWindowIcon(QIcon(":/PreMarket-icon.png"));Market market;if(app.arguments().contains("--self-test"))return market.selfTest()?0:1;QQuickStyle::setStyle("Basic");QQmlApplicationEngine engine;engine.rootContext()->setContextProperty("market",&market);engine.loadFromModule("Fred.PreMarket","Main");if(engine.rootObjects().isEmpty())return 1;return app.exec();}
