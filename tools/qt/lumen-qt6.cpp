// Lumen Qt 6 runner: previews the SDDM login theme and runs the Lumen picker app.
// In preview mode it provides SDDM-like context objects so Main.qml can be tested
// without changing, stopping or restarting the real display manager.
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQuickItem>
#include <QQuickWindow>
#include <QAbstractListModel>
#include <QHash>
#include <QByteArray>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QKeyEvent>
#include <QProcess>
#include <QSettings>
#include <QTimer>
#include <QUrl>
#include <QVariant>
#include <QDebug>
#include <cstdio>
#include <cstdlib>

static void logHandler(QtMsgType, const QMessageLogContext &, const QString &msg) {
    fprintf(stderr, "%s\n", qPrintable(msg));
    fflush(stderr);
}

class SddmStub : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString hostName READ hostName CONSTANT)
    Q_PROPERTY(bool canPowerOff READ canPowerOff CONSTANT)
    Q_PROPERTY(bool canReboot READ canReboot CONSTANT)
    Q_PROPERTY(bool canSuspend READ canSuspend CONSTANT)
public:
    explicit SddmStub(QObject *p = nullptr) : QObject(p) {}
    QString hostName() const { return "lumen-preview"; }
    bool canPowerOff() const { return true; }
    bool canReboot() const { return true; }
    bool canSuspend() const { return false; }
    Q_INVOKABLE void login(const QString &user, const QString &password, int sessionIndex) {
        qInfo() << "SDDM login()" << user << "passwordLen=" << password.length() << "session=" << sessionIndex;
        if (password == QLatin1String("wrong") || std::getenv("LUMEN_LOGIN_FAIL"))
            emit loginFailed();
        else
            emit loginSucceeded();
    }
    Q_INVOKABLE void reboot() { qInfo() << "SDDM reboot()"; }
    Q_INVOKABLE void powerOff() { qInfo() << "SDDM powerOff()"; }
signals:
    void loginFailed();
    void loginSucceeded();
    void informationMessage(const QString &message);
};

class ConfigStub : public QObject {
    Q_OBJECT
public:
    explicit ConfigStub(QString themeDir, QObject *p = nullptr)
        : QObject(p), m_dir(std::move(themeDir)) {}
    Q_INVOKABLE QString stringValue(const QString &key) const {
        if (key == QLatin1String("current")) {
            const char *env = std::getenv("LUMEN_THEME");
            if (env && *env) return QString::fromUtf8(env);
            for (const QString &name : {QStringLiteral("theme.conf.user"), QStringLiteral("theme.conf")}) {
                QSettings s(m_dir + QLatin1Char('/') + name, QSettings::IniFormat);
                QString v = s.value(QStringLiteral("current")).toString();
                if (!v.isEmpty()) return v;
            }
            return QStringLiteral("star");
        }
        return {};
    }
    Q_INVOKABLE bool boolValue(const QString &) const { return false; }
    Q_INVOKABLE int intValue(const QString &) const { return 0; }
private:
    QString m_dir;
};

class ListStub : public QAbstractListModel {
    Q_OBJECT
    Q_PROPERTY(int lastIndex READ lastIndex CONSTANT)
    Q_PROPERTY(QString lastUser READ lastUser CONSTANT)
    Q_PROPERTY(int count READ rowCount CONSTANT)
public:
    struct Row { QVariantMap values; };
    explicit ListStub(QObject *p = nullptr) : QAbstractListModel(p) {}
    int rowCount(const QModelIndex & = {}) const override { return m_rows.size(); }
    QVariant data(const QModelIndex &idx, int role) const override {
        if (!idx.isValid() || idx.row() < 0 || idx.row() >= m_rows.size()) return {};
        return m_rows.at(idx.row()).values.value(QString::fromUtf8(roleNames().value(role)));
    }
    int lastIndex() const { return 0; }
    QString lastUser() const {
        return m_rows.isEmpty() ? QStringLiteral("preview")
                                : m_rows.first().values.value(QStringLiteral("name")).toString();
    }
protected:
    QHash<int, QByteArray> roleNames() const override { return m_roles; }
    void setRoles(QHash<int, QByteArray> r) { m_roles = std::move(r); }
    void append(Row row) { beginInsertRows({}, rowCount(), rowCount()); m_rows.append(std::move(row)); endInsertRows(); }
private:
    QList<Row> m_rows;
    QHash<int, QByteArray> m_roles;
};

class UserModelStub : public ListStub {
    Q_OBJECT
public:
    explicit UserModelStub(QObject *p = nullptr) : ListStub(p) {
        setRoles({{Qt::UserRole + 1, "name"}, {Qt::UserRole + 2, "realName"},
                  {Qt::UserRole + 3, "homeDir"}, {Qt::UserRole + 4, "icon"},
                  {Qt::UserRole + 5, "needsPassword"}});
        const char *u = std::getenv("LUMEN_USER");
        const char *r = std::getenv("LUMEN_REALNAME");
        Row row;
        row.values["name"] = u ? QString::fromUtf8(u) : QStringLiteral("preview");
        row.values["realName"] = r ? QString::fromUtf8(r) : QStringLiteral("Preview User");
        row.values["homeDir"] = QStringLiteral("/home/preview");
        row.values["icon"] = QString();
        row.values["needsPassword"] = true;
        append(row);
    }
};

class SessionModelStub : public ListStub {
    Q_OBJECT
public:
    explicit SessionModelStub(QObject *p = nullptr) : ListStub(p) {
        setRoles({{Qt::UserRole + 1, "name"}, {Qt::UserRole + 2, "exec"},
                  {Qt::UserRole + 3, "comment"}, {Qt::UserRole + 4, "file"}});
        Row row;
        row.values["name"] = QStringLiteral("Lumen Preview");
        row.values["exec"] = QStringLiteral("/bin/true");
        row.values["comment"] = QStringLiteral("Preview session");
        row.values["file"] = QStringLiteral("lumen.desktop");
        append(row);
    }
};

class KeyboardStub : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool capsLock READ capsLock CONSTANT)
public:
    bool capsLock() const { return false; }
};

class LumenApi : public QObject {
    Q_OBJECT
    Q_PROPERTY(QString themeRoot READ themeRoot CONSTANT)
    Q_PROPERTY(QString current READ current NOTIFY currentChanged)
public:
    explicit LumenApi(QString themeDir, QString cli, QObject *p = nullptr)
        : QObject(p), m_dir(std::move(themeDir)), m_cli(std::move(cli)) {}
    QString themeRoot() const { return QUrl::fromLocalFile(m_dir).toString() + QLatin1Char('/'); }
    QString current() const {
        ConfigStub c(m_dir);
        return c.stringValue(QStringLiteral("current"));
    }
    Q_INVOKABLE bool setTheme(const QString &id) {
        if (m_cli.isEmpty() || !QFileInfo::exists(m_cli)) return false;
        bool ok = QProcess::execute(m_cli, {QStringLiteral("set"), id}) == 0;
        if (ok) emit currentChanged();
        return ok;
    }
    Q_INVOKABLE void testTheme(const QString &id) const {
        if (m_cli.isEmpty() || !QFileInfo::exists(m_cli)) return;
        QProcess::startDetached(m_cli, {QStringLiteral("test"), id});
    }
signals:
    void currentChanged();
private:
    QString m_dir, m_cli;
};

static QQuickItem *findInput(QQuickItem *item) {
    if (!item) return nullptr;
    if (item->objectName() == QLatin1String("input")) return item;
    for (QQuickItem *c : item->childItems())
        if (QQuickItem *r = findInput(c)) return r;
    return nullptr;
}
static QQuickItem *focused(QQuickWindow *win) {
    if (!win) return nullptr;
    QQuickItem *f = win->activeFocusItem();
    if (!f) f = findInput(win->contentItem());
    if (f) f->forceActiveFocus();
    return f;
}
static bool sendText(QQuickWindow *win, const QString &text) {
    QQuickItem *f = focused(win);
    if (!f) return false;
    for (const QChar &ch : text) {
        int key = ch.isLetter() ? Qt::Key_A + ch.toLower().unicode() - 'a' : 0;
        QKeyEvent press(QEvent::KeyPress, key, Qt::NoModifier, QString(ch));
        QCoreApplication::sendEvent(f, &press);
        QKeyEvent release(QEvent::KeyRelease, key, Qt::NoModifier, QString(ch));
        QCoreApplication::sendEvent(f, &release);
    }
    return true;
}
static void sendReturn(QQuickWindow *win) {
    QQuickItem *f = focused(win);
    if (!f) return;
    QKeyEvent press(QEvent::KeyPress, Qt::Key_Return, Qt::NoModifier);
    QCoreApplication::sendEvent(f, &press);
    QKeyEvent release(QEvent::KeyRelease, Qt::Key_Return, Qt::NoModifier);
    QCoreApplication::sendEvent(f, &release);
}

int main(int argc, char **argv) {
    qInstallMessageHandler(logHandler);
    QGuiApplication app(argc, argv);

    QString mode = QStringLiteral("preview");
    QString qml, out, out2, typeText, themeDir, cliPath;
    int width = 1280, height = 720, waitMs = 400;
    bool enter = false, autoQuit = false, verify = false;
    int frames = 0, frameNo = 0;
    QString frameDir;
    for (int i = 1; i < argc; ++i) {
        QString a = QString::fromLocal8Bit(argv[i]);
        auto next = [&]() -> QString { return (i + 1 < argc) ? QString::fromLocal8Bit(argv[++i]) : QString(); };
        if (a == QLatin1String("--mode")) mode = next();
        else if (a == QLatin1String("--qml")) qml = next();
        else if (a == QLatin1String("--root")) themeDir = next();
        else if (a == QLatin1String("--cli")) cliPath = next();
        else if (a == QLatin1String("--theme")) qputenv("LUMEN_THEME", next().toUtf8());
        else if (a == QLatin1String("--out")) { out = next(); autoQuit = true; }
        else if (a == QLatin1String("--out2")) out2 = next();
        else if (a == QLatin1String("--type")) { typeText = next(); autoQuit = true; }
        else if (a == QLatin1String("--enter")) { enter = true; autoQuit = true; }
        else if (a == QLatin1String("--wait")) { waitMs = next().toInt(); autoQuit = true; }
        else if (a == QLatin1String("--width")) width = next().toInt();
        else if (a == QLatin1String("--height")) height = next().toInt();
        else if (a == QLatin1String("--verify")) { verify = true; autoQuit = true; }
        else if (a == QLatin1String("--frames")) { frames = next().toInt(); autoQuit = true; }
        else if (a == QLatin1String("--frame-dir")) frameDir = next();
    }
    if (themeDir.isEmpty()) {
        const char *envDir = std::getenv("LUMEN_THEME_DIR");
        if (envDir && *envDir) themeDir = QString::fromUtf8(envDir);
        else {
            // Source checkout: bin/lumen-qt6 -> ../sddm/lumen
            QDir d(QFileInfo(argv[0]).absoluteDir());
            if (d.cd(QStringLiteral("../sddm/lumen"))) themeDir = d.absolutePath();
            else themeDir = QStringLiteral("/usr/share/sddm/themes/lumen");
        }
    }
    if (qml.isEmpty())
        qml = mode == QLatin1String("gui") ? themeDir + QStringLiteral("/../tools/qt/main.qml")
                                           : themeDir + QStringLiteral("/Main.qml");
    QUrl url = QUrl::fromLocalFile(QFileInfo(qml).absoluteFilePath());

    // Context objects outlive the engine (destroyed in reverse order).
    SddmStub sddm;
    ConfigStub config(themeDir);
    UserModelStub users;
    SessionModelStub sessions;
    KeyboardStub keyboard;
    LumenApi lumen(themeDir, cliPath);
    QQmlEngine engine;
    engine.rootContext()->setContextProperty("sddm", &sddm);
    engine.rootContext()->setContextProperty("config", &config);
    engine.rootContext()->setContextProperty("userModel", &users);
    engine.rootContext()->setContextProperty("sessionModel", &sessions);
    engine.rootContext()->setContextProperty("keyboard", &keyboard);
    engine.rootContext()->setContextProperty("lumen", &lumen);
    engine.rootContext()->setContextProperty("lumenRoot", QUrl::fromLocalFile(themeDir).toString() + QLatin1Char('/'));

    QQmlComponent comp(&engine, url);
    QObject *obj = comp.create(engine.rootContext());
    if (!obj) {
        qWarning() << "QML error:" << comp.errorString();
        return 1;
    }
    QQuickWindow *win = qobject_cast<QQuickWindow *>(obj);
    if (!win) {
        auto *item = qobject_cast<QQuickItem *>(obj);
        if (!item) { qWarning() << "Root is neither QQuickWindow nor QQuickItem"; return 1; }
        win = new QQuickWindow;
        win->setWidth(width);
        win->setHeight(height);
        win->setColor(Qt::black);
        item->setParentItem(win->contentItem());
        item->setSize(QSize(width, height));
    } else {
        win->setWidth(width);
        win->setHeight(height);
    }
    win->show();

    if (frames > 0) {
        QDir().mkpath(frameDir);
        auto *t = new QTimer(&app);
        QObject::connect(t, &QTimer::timeout, [&]() {
            if (frameNo == 3 && !typeText.isEmpty()) sendText(win, typeText);
            if (frameNo == 6 && enter) sendReturn(win);
            QImage img = win->grabWindow();
            img.save(frameDir + QStringLiteral("/frame-%1.png").arg(frameNo, 3, 10, QLatin1Char('0')));
            ++frameNo;
            if (frameNo >= frames) QCoreApplication::quit();
        });
        t->start(120);
    } else if (autoQuit) {
        QTimer::singleShot(waitMs, [&]() {
            if (!out.isEmpty()) {
                QImage img = win->grabWindow();
                if (!img.save(out)) qWarning() << "Could not save" << out;
                else qInfo() << "saved" << out;
                if (verify) {
                    QSet<QRgb> colors;
                    for (int y = 0; y < img.height(); y += 4)
                        for (int x = 0; x < img.width(); x += 4)
                            colors.insert(img.pixel(x, y));
                    qInfo() << "preview distinct sampled colors=" << colors.size();
                    if (colors.size() <= 10) { qWarning() << "Preview appears blank"; ::exit(1); }
                }
            }
            if (!typeText.isEmpty()) sendText(win, typeText);
            if (enter) sendReturn(win);
            if (!out2.isEmpty())
                QTimer::singleShot(900, [&]() {
                    QImage img = win->grabWindow();
                    if (!img.save(out2)) qWarning() << "Could not save" << out2;
                    else qInfo() << "saved" << out2;
                    QCoreApplication::quit();
                });
            else
                QCoreApplication::quit();
        });
    }
    return app.exec();
}
#include "lumen-qt6.moc"
