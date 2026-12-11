// =============================================================
//  Backend: the bridge between the QML screens and the classes in cap.h
//  The screens call these functions, and they use the same classes
//  and data as the console version.
// =============================================================

#ifndef BACKEND_H
#define BACKEND_H

#include <QObject>
#include <QString>
#include <QStringList>
#include <QVariantList>
#include <QVariantMap>

class User;

class Backend : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString screen READ screen NOTIFY screenChanged)
    Q_PROPERTY(QString userId READ userId NOTIFY screenChanged)
    Q_PROPERTY(QString userName READ userName NOTIFY screenChanged)
    Q_PROPERTY(QString role READ role NOTIFY screenChanged)
    Q_PROPERTY(QString sessionType READ sessionType NOTIFY screenChanged)

public:
    explicit Backend(QObject* parent = nullptr);
    ~Backend();

    QString screen() const { return currentScreen; }
    QString userId() const;
    QString userName() const;
    QString role() const;
    QString sessionType() const;

    // Called by showMenu() of each kind of user (polymorphism)
    void openDashboard(QString name);

    // ----- Login and passwords -----
    Q_INVOKABLE QString login(QString id, QString password);
    Q_INVOKABLE QString setFirstPassword(QString newPassword, QString confirm);
    Q_INVOKABLE QString changePassword(QString oldPassword, QString newPassword, QString confirm);
    Q_INVOKABLE void logout();

    // ----- Student -----
    Q_INVOKABLE QVariantMap profile();
    Q_INVOKABLE QVariantMap enterCode(QString code);
    Q_INVOKABLE QVariantList myAttendance();
    Q_INVOKABLE QVariantList warnings();

    // ----- Doctor / TA -----
    Q_INVOKABLE QVariantList myCourses();
    Q_INVOKABLE QVariantMap openSession();
    Q_INVOKABLE QString startAttendance(QString courseCode);
    Q_INVOKABLE QString addToSession(QString studentId);
    Q_INVOKABLE QString removeFromSession(QString studentId);
    Q_INVOKABLE QString setBonus(QString studentId, int bonus);
    Q_INVOKABLE QString closeAttendance();
    Q_INVOKABLE QVariantMap courseReport(QString courseCode);
    Q_INVOKABLE QString exportCourse(QString courseCode, QString fileUrl);
    Q_INVOKABLE QVariantList sessionNumbers(QString courseCode);
    Q_INVOKABLE QVariantList sessionRecords(QString courseCode, int number);
    // Attendance grades page: any lecture (or section) of the course, open or closed
    Q_INVOKABLE QVariantList studentsToAdd(QString courseCode, int number, QString search);
    Q_INVOKABLE QString addToLecture(QString courseCode, int number, QString studentId);
    Q_INVOKABLE QString removeFromLecture(QString courseCode, int number, QString studentId);
    Q_INVOKABLE QString setLectureBonus(QString courseCode, int number, QString studentId, int bonus);
    Q_INVOKABLE QString setExcused(QString courseCode, int number, QString studentId, bool excused);

    // ----- Admin -----
    Q_INVOKABLE QVariantList allCourses();
    Q_INVOKABLE QVariantList staffList(QString role);
    Q_INVOKABLE QString addCourse(QString code, QString name, int level, QString doctorId,
                                  QString taId, QString lectureTime, QString sectionTime);
    Q_INVOKABLE QString deleteCourse(QString code);
    Q_INVOKABLE QVariantList allStudents(QString search);

    // ----- Numbers for the home screen of each user -----
    Q_INVOKABLE QVariantMap homeStats();

    // ----- QR code: the black and white squares for a text (the attendance code) -----
    Q_INVOKABLE QVariantMap qrCode(QString text);

    // ----- OS Demo (Operating Systems project) -----
    // Starts demo 1 (bonus process), 2 (attendance threads) or 3 (race test)
    // in a background thread. Returns an error message, or "" if it started
    Q_INVOKABLE QString runOsDemo(int demo, QString courseCode);
    Q_INVOKABLE bool osBusy();                    // true while a demo is running
    Q_INVOKABLE QStringList osLogLines(int from); // the log lines from this number to the end
    Q_INVOKABLE void clearOsLog();
    Q_INVOKABLE QVariantMap raceResult();         // the last race test numbers

signals:
    void screenChanged();

private:
    User* currentUser;
    QString currentScreen;
    void setScreen(QString name);
};

// The one Backend object of the program (used by showMenu)
extern Backend* backend;

#endif
