// =============================================================
//  Backend: the bridge between the QML screens and the classes in cap.h
// =============================================================

#include "Backend.h"
#include <QStringList>
#include <QUrl>
#include <private/qzipwriter_p.h>   // Qt's zip writer (an .xlsx file is a zip file)
#define NOMINMAX                     // stops windows.h from adding min / max (they break Qt)
#include <windows.h>                 // must come before cap.h
#include <sstream>
#include "../core/cap.h"
#include "../os/os_features.h"       // the OS features (same code as the console)
#include "qrcodegen/qrcodegen.hpp"   // free QR code library (Project Nayuki, MIT license)

Backend* backend = nullptr;

// Small helpers to change between std::string (cap.h) and QString (Qt)
static QString q(string text) { return QString::fromStdString(text); }
static string s(QString text) { return text.trimmed().toStdString(); }


// =============================================================
//  showMenu() of every kind of user, GUI version.
//  The login screen calls user->showMenu(), and every kind of user
//  opens its own dashboard (polymorphism, like the console version).
// =============================================================
void Student::showMenu() { backend->openDashboard("student"); }
void Staff::showMenu()   { backend->openDashboard("staff"); }
void Admin::showMenu()   { backend->openDashboard("admin"); }


Backend::Backend(QObject* parent) : QObject(parent)
{
    backend = this;
    currentUser = nullptr;
    currentScreen = "login";

    srand((unsigned int)time(0));

    // Load the saved data (the same as main() in the console version)
    if (!loadUsers())
    {
        users[userCount] = new Admin("admin", "System Admin", "admin");
        userCount++;
        loadStaffFile();
        loadStudentsFile();
    }
    if (!loadCourses())
    {
        loadCoursesFile();
    }
    loadSessions();
    loadRecords();
    saveData();
}

Backend::~Backend()
{
    for (int i = 0; i < userCount; i++) delete users[i];
    for (int i = 0; i < courseCount; i++) delete courses[i];
    for (int i = 0; i < sessionCount; i++) delete sessions[i];
    for (int i = 0; i < recordCount; i++) delete records[i];
}

QString Backend::userId() const { return currentUser ? q(currentUser->getId()) : ""; }
QString Backend::userName() const { return currentUser ? q(currentUser->getName()) : ""; }
QString Backend::role() const { return currentUser ? q(currentUser->getRole()) : ""; }

QString Backend::sessionType() const
{
    Staff* staff = dynamic_cast<Staff*>(currentUser);
    return staff ? q(staff->getSessionType()) : "";
}

void Backend::setScreen(QString name)
{
    currentScreen = name;
    emit screenChanged();
}

void Backend::openDashboard(QString name)
{
    setScreen(name);
}


// =============================================================
//  Login and passwords
// =============================================================

QString Backend::login(QString id, QString password)
{
    User* user = findUser(s(id));
    if (user == nullptr || !user->checkPassword(s(password)))
    {
        return "Wrong username or password.";
    }
    currentUser = user;

    if (user->mustChangePassword())
    {
        setScreen("firstPassword");
        return "";
    }

    // Polymorphism: every kind of user opens its own dashboard
    user->showMenu();
    return "";
}

QString Backend::setFirstPassword(QString newPassword, QString confirm)
{
    if (currentUser == nullptr) return "Wrong username or password.";
    if (newPassword != confirm) return "The two passwords are not the same.";
    if (!currentUser->setPassword(s(newPassword)))
    {
        return "Password must be at least 4 characters (and not your ID).";
    }
    saveData();
    currentUser->showMenu();
    return "";
}

QString Backend::changePassword(QString oldPassword, QString newPassword, QString confirm)
{
    if (currentUser == nullptr) return "Wrong username or password.";
    if (!currentUser->checkPassword(s(oldPassword))) return "Wrong password.";
    if (newPassword != confirm) return "The two passwords are not the same.";
    if (!currentUser->setPassword(s(newPassword)))
    {
        return "Password must be at least 4 characters (and not your ID).";
    }
    saveData();
    return "";
}

void Backend::logout()
{
    saveData();
    currentUser = nullptr;
    setScreen("login");
}


// =============================================================
//  Student
// =============================================================

QVariantMap Backend::profile()
{
    QVariantMap map;
    Student* student = dynamic_cast<Student*>(currentUser);
    if (student == nullptr) return map;
    map["id"] = q(student->getId());
    map["name"] = q(student->getName());
    map["college"] = q(student->getCollege());
    map["major"] = q(student->getMajor());
    map["level"] = student->getLevel();
    map["lectureGroup"] = q(student->getLectureGroup());
    map["sectionGroup"] = q(student->getSectionGroup());
    return map;
}

QVariantMap Backend::enterCode(QString codeText)
{
    QVariantMap result;
    result["ok"] = false;
    Student* student = dynamic_cast<Student*>(currentUser);
    if (student == nullptr) return result;

    bool isNumber = false;
    int code = codeText.toInt(&isNumber);
    if (!isNumber)
    {
        result["message"] = "Wrong code, or the attendance is closed.";
        return result;
    }

    for (int i = 0; i < sessionCount; i++)
    {
        if (sessions[i]->isOpen() && sessions[i]->getCode() == code)
        {
            int c = findCourse(sessions[i]->getCourseCode());
            if (c == -1 || !courses[c]->hasStudent(student))
            {
                continue;   // this course is not for the student's groups
            }
            if (findRecord(i, student->getId()) != -1)
            {
                result["message"] = "You are already present.";
                return result;
            }
            addRecord(i, student->getId());
            saveData();
            result["ok"] = true;
            result["message"] = "Attendance recorded";
            result["course"] = q(courses[c]->getName());
            result["type"] = q(sessions[i]->getType());
            result["number"] = sessions[i]->getNumber();
            return result;
        }
    }
    result["message"] = "Wrong code, or the attendance is closed.";
    return result;
}

// Present / absent for every lecture (or section) of one course
static QVariantMap typeAttendance(Student* student, string courseCode, string type)
{
    QVariantList items;
    int attended = 0;
    for (int i = 0; i < sessionCount; i++)
    {
        if (sessions[i]->getCourseCode() == courseCode && sessions[i]->getType() == type)
        {
            QVariantMap item;
            item["number"] = sessions[i]->getNumber();
            int r = findRecord(i, student->getId());
            item["present"] = (r != -1);
            item["grade"] = (r != -1) ? records[r]->getGrade() : 0;
            item["bonus"] = (r != -1) ? records[r]->getBonus() : 0;
            item["excused"] = (r != -1) && records[r]->isExcused();
            if (r != -1) attended++;
            items.append(item);
        }
    }
    QVariantMap map;
    map["attended"] = attended;
    map["absent"] = countAbsences(student->getId(), courseCode, type);
    map["total"] = items.size();
    map["items"] = items;
    return map;
}

QVariantList Backend::myAttendance()
{
    QVariantList list;
    Student* student = dynamic_cast<Student*>(currentUser);
    if (student == nullptr) return list;

    for (int i = 0; i < courseCount; i++)
    {
        if (courses[i]->hasStudent(student))
        {
            QVariantMap course;
            course["code"] = q(courses[i]->getCode());
            course["name"] = q(courses[i]->getName());
            course["lectures"] = typeAttendance(student, courses[i]->getCode(), "Lecture");
            course["sections"] = typeAttendance(student, courses[i]->getCode(), "Section");
            list.append(course);
        }
    }
    return list;
}


// Courses where the student missed 4 lectures (or sections) or more
QVariantList Backend::warnings()
{
    QVariantList list;
    Student* student = dynamic_cast<Student*>(currentUser);
    if (student == nullptr) return list;

    for (int i = 0; i < courseCount; i++)
    {
        if (!courses[i]->hasStudent(student)) continue;
        string types[2] = { "Lecture", "Section" };
        for (int t = 0; t < 2; t++)
        {
            int absent = countAbsences(student->getId(), courses[i]->getCode(), types[t]);
            if (absent >= WARNING_ABSENCES)
            {
                QVariantMap map;
                map["course"] = q(courses[i]->getName());
                map["type"] = q(types[t]);
                map["absent"] = absent;
                list.append(map);
            }
        }
    }
    return list;
}


// =============================================================
//  Doctor / TA
// =============================================================

QVariantList Backend::myCourses()
{
    QVariantList list;
    Staff* staff = dynamic_cast<Staff*>(currentUser);
    if (staff == nullptr) return list;

    string type = staff->getSessionType();
    for (int i = 0; i < courseCount; i++)
    {
        if (courses[i]->isTaughtBy(staff->getId()))
        {
            QVariantMap course;
            course["code"] = q(courses[i]->getCode());
            course["name"] = q(courses[i]->getName());
            course["level"] = courses[i]->getLevel();
            course["time"] = q(type == "Lecture" ? courses[i]->getLectureTime() : courses[i]->getSectionTime());
            course["given"] = countSessions(courses[i]->getCode(), type);
            list.append(course);
        }
    }
    return list;
}

QVariantMap Backend::openSession()
{
    QVariantMap map;
    map["open"] = false;
    if (currentUser == nullptr) return map;

    int s = findOpenSession(currentUser->getId());
    if (s == -1) return map;

    int c = findCourse(sessions[s]->getCourseCode());
    map["open"] = true;
    map["course"] = q(sessions[s]->getCourseCode());
    map["courseName"] = (c != -1) ? q(courses[c]->getName()) : q(sessions[s]->getCourseCode());
    map["type"] = q(sessions[s]->getType());
    map["number"] = sessions[s]->getNumber();
    map["code"] = sessions[s]->getCode();

    QVariantList present;
    for (int i = recordCount - 1; i >= 0; i--)   // newest first
    {
        if (records[i]->getSessionIndex() == s)
        {
            QVariantMap student;
            string id = records[i]->getStudentId();
            Student* st = findStudent(id);
            student["id"] = q(id);
            student["name"] = st ? q(st->getName()) : q(id);
            student["bonus"] = records[i]->getBonus();
            present.append(student);
        }
    }
    map["students"] = present;
    return map;
}

QString Backend::startAttendance(QString courseCode)
{
    Staff* staff = dynamic_cast<Staff*>(currentUser);
    if (staff == nullptr) return "You do not teach this course.";
    if (findOpenSession(staff->getId()) != -1) return "Close the open attendance first.";
    if (sessionCount == MAX_SESSIONS) return "No space for more sessions.";

    int courseIndex = findCourse(s(courseCode));
    if (courseIndex == -1 || !courses[courseIndex]->isTaughtBy(staff->getId()))
    {
        return "You do not teach this course.";
    }

    // A random 4-digit code (1000 to 9999). Two open sessions cannot have the same code
    int code = 0;
    bool used = true;
    while (used)
    {
        code = rand() % 9000 + 1000;
        used = false;
        for (int i = 0; i < sessionCount; i++)
        {
            if (sessions[i]->isOpen() && sessions[i]->getCode() == code)
            {
                used = true;
            }
        }
    }

    string type = staff->getSessionType();
    string code2 = courses[courseIndex]->getCode();
    int number = countSessions(code2, type) + 1;
    sessions[sessionCount] = new Session(code2, type, number, code, staff->getId());
    sessionCount++;
    saveData();
    return "";
}

QString Backend::addToSession(QString studentId)
{
    if (currentUser == nullptr) return "There is no open attendance.";
    int s = findOpenSession(currentUser->getId());
    if (s == -1) return "There is no open attendance.";

    string id = ::s(studentId);
    if (findStudent(id) == nullptr) return "There is no student with this ID.";
    if (findRecord(s, id) != -1) return "This student is already present.";

    addRecord(s, id);
    saveData();
    return "";
}

QString Backend::removeFromSession(QString studentId)
{
    if (currentUser == nullptr) return "There is no open attendance.";
    int s = findOpenSession(currentUser->getId());
    if (s == -1) return "There is no open attendance.";

    int r = findRecord(s, ::s(studentId));
    if (r == -1) return "This student is not in the attendance.";

    deleteRecord(r);
    saveData();
    return "";
}

// Bonus for a student in the open attendance (0 to 5)
QString Backend::setBonus(QString studentId, int bonus)
{
    if (currentUser == nullptr) return "There is no open attendance.";
    int s = findOpenSession(currentUser->getId());
    if (s == -1) return "There is no open attendance.";

    int r = findRecord(s, ::s(studentId));
    if (r == -1) return "This student is not in the attendance.";
    if (!records[r]->setBonus(bonus)) return "The bonus must be from 0 to 5.";
    saveData();
    return "";
}

QString Backend::closeAttendance()
{
    if (currentUser == nullptr) return "There is no open attendance.";
    int s = findOpenSession(currentUser->getId());
    if (s == -1) return "There is no open attendance.";
    sessions[s]->close();
    saveData();
    return "";
}

QVariantMap Backend::courseReport(QString courseCode)
{
    QVariantMap map;
    Staff* staff = dynamic_cast<Staff*>(currentUser);
    int c = findCourse(s(courseCode));
    if (staff == nullptr || c == -1 || !courses[c]->isTaughtBy(staff->getId())) return map;

    Course* course = courses[c];
    string type = staff->getSessionType();
    int total = countSessions(course->getCode(), type);

    QVariantList list;
    for (int i = 0; i < studentCount; i++)
    {
        if (!course->hasStudent(students[i])) continue;

        int attended = 0;
        int bonus = 0;
        for (int k = 0; k < sessionCount; k++)
        {
            if (sessions[k]->getCourseCode() != course->getCode() || sessions[k]->getType() != type) continue;
            int r = findRecord(k, students[i]->getId());
            if (r != -1)
            {
                attended++;
                bonus += records[r]->getBonus();
            }
        }
        QVariantMap row;
        row["bonus"] = bonus;
        row["id"] = q(students[i]->getId());
        row["name"] = q(students[i]->getName());
        row["group"] = q(type == "Lecture" ? students[i]->getLectureGroup() : students[i]->getSectionGroup());
        row["attended"] = attended;
        list.append(row);
    }
    map["name"] = q(course->getName());
    map["total"] = total;
    map["students"] = list;
    return map;
}

// ----- Small helpers for the Excel file -----
// Column name in Excel: 0 -> A, 1 -> B, ... 25 -> Z, 26 -> AA
static QString columnName(int index)
{
    QString name;
    index++;
    while (index > 0)
    {
        int rest = (index - 1) % 26;
        name = QChar('A' + rest) + name;
        index = (index - 1) / 26;
    }
    return name;
}
// Text inside XML: & < > must be written as &amp; &lt; &gt;
static QString xmlText(QString text)
{
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
}
static QString textCell(int column, int row, QString text, bool bold = false)
{
    return "<c r=\"" + columnName(column) + QString::number(row) + "\" t=\"inlineStr\"" + (bold ? " s=\"1\"" : "")
           + "><is><t>" + xmlText(text) + "</t></is></c>";
}
static QString numberCell(int column, int row, double value)
{
    return "<c r=\"" + columnName(column) + QString::number(row) + "\"><v>" + QString::number(value) + "</v></c>";
}

// Writes the attendance of every student of the course to an Excel file (.xlsx).
// One row for every student, one column for every lecture (or section):
// 1 = present, 0 = absent, E = absent with an excuse. Then the total, the grade out of 5 and the bonus.
// An .xlsx file is a zip file with a few XML files inside; QZipWriter (from Qt) makes the zip.
QString Backend::exportCourse(QString courseCode, QString fileUrl)
{
    Staff* staff = dynamic_cast<Staff*>(currentUser);
    int c = findCourse(s(courseCode));
    if (staff == nullptr || c == -1 || !courses[c]->isTaughtBy(staff->getId())) return "You do not teach this course.";

    QString path = QUrl(fileUrl).toLocalFile();
    if (path == "") path = fileUrl;
    if (!path.endsWith(".xlsx", Qt::CaseInsensitive)) path += ".xlsx";

    Course* course = courses[c];
    string type = staff->getSessionType();

    // The lectures (or sections) of this course, in order
    int list[MAX_SESSIONS];
    int count = 0;
    for (int number = 1; number <= countSessions(course->getCode(), type); number++)
    {
        int k = findSession(course->getCode(), type, number);
        if (k != -1) list[count++] = k;
    }

    // ----- The rows of the sheet -----
    QString rows;
    int longestName = 10;
    int row = 1;
    rows += "<row r=\"1\">";
    rows += textCell(0, 1, "ID", true) + textCell(1, 1, "Name", true) + textCell(2, 1, "Group", true);
    for (int k = 0; k < count; k++) rows += textCell(3 + k, 1, q(type) + " " + QString::number(sessions[list[k]]->getNumber()), true);
    rows += textCell(3 + count, 1, "Total attended", true) + textCell(4 + count, 1, "Out of 5", true) + textCell(5 + count, 1, "Bonus", true);
    rows += "</row>";

    for (int i = 0; i < studentCount; i++)
    {
        if (!course->hasStudent(students[i])) continue;
        row++;
        QString name = q(students[i]->getName());
        if (name.length() > longestName) longestName = name.length();
        string group = (type == "Lecture") ? students[i]->getLectureGroup() : students[i]->getSectionGroup();

        rows += "<row r=\"" + QString::number(row) + "\">";
        rows += textCell(0, row, q(students[i]->getId())) + textCell(1, row, name) + textCell(2, row, q(group));

        int attended = 0;
        int bonus = 0;
        for (int k = 0; k < count; k++)
        {
            int r = findRecord(list[k], students[i]->getId());
            if (r == -1) rows += numberCell(3 + k, row, 0);
            else
            {
                if (records[r]->isExcused()) rows += textCell(3 + k, row, "E");
                else rows += numberCell(3 + k, row, 1);
                attended++;
                bonus += records[r]->getBonus();
            }
        }
        double outOf5 = (count == 0) ? 0 : qRound(attended * 50.0 / count) / 10.0;   // one digit after the point
        rows += numberCell(3 + count, row, attended) + numberCell(4 + count, row, outOf5) + numberCell(5 + count, row, bonus);
        rows += "</row>";
    }

    // ----- Column widths: the ID and the whole name fit -----
    QString cols = "<cols>";
    cols += "<col min=\"1\" max=\"1\" width=\"14\" customWidth=\"1\"/>";
    cols += "<col min=\"2\" max=\"2\" width=\"" + QString::number(longestName + 4) + "\" customWidth=\"1\"/>";
    cols += "<col min=\"3\" max=\"3\" width=\"9\" customWidth=\"1\"/>";
    if (count > 0) cols += "<col min=\"4\" max=\"" + QString::number(3 + count) + "\" width=\"11\" customWidth=\"1\"/>";
    cols += "<col min=\"" + QString::number(4 + count) + "\" max=\"" + QString::number(6 + count) + "\" width=\"15\" customWidth=\"1\"/>";
    cols += "</cols>";

    QString sheet = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
        "<worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">"
        "<sheetViews><sheetView workbookViewId=\"0\"><pane ySplit=\"1\" topLeftCell=\"A2\" activePane=\"bottomLeft\" state=\"frozen\"/></sheetView></sheetViews>"
        + cols + "<sheetData>" + rows + "</sheetData></worksheet>";

    // ----- The other small files every .xlsx needs -----
    QString contentTypes = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
        "<Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\">"
        "<Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/>"
        "<Default Extension=\"xml\" ContentType=\"application/xml\"/>"
        "<Override PartName=\"/xl/workbook.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/>"
        "<Override PartName=\"/xl/worksheets/sheet1.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml\"/>"
        "<Override PartName=\"/xl/styles.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml\"/>"
        "</Types>";
    QString rels = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
        "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
        "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument\" Target=\"xl/workbook.xml\"/>"
        "</Relationships>";
    QString workbook = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
        "<workbook xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\" xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\">"
        "<sheets><sheet name=\"" + xmlText(q(course->getCode())) + "\" sheetId=\"1\" r:id=\"rId1\"/></sheets></workbook>";
    QString workbookRels = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
        "<Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\">"
        "<Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Target=\"worksheets/sheet1.xml\"/>"
        "<Relationship Id=\"rId2\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles\" Target=\"styles.xml\"/>"
        "</Relationships>";
    // Style 0 = normal, style 1 = bold (the first row)
    QString styles = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
        "<styleSheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">"
        "<fonts count=\"2\"><font><sz val=\"11\"/><name val=\"Calibri\"/></font><font><b/><sz val=\"11\"/><name val=\"Calibri\"/></font></fonts>"
        "<fills count=\"2\"><fill><patternFill patternType=\"none\"/></fill><fill><patternFill patternType=\"gray125\"/></fill></fills>"
        "<borders count=\"1\"><border><left/><right/><top/><bottom/><diagonal/></border></borders>"
        "<cellStyleXfs count=\"1\"><xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\"/></cellStyleXfs>"
        "<cellXfs count=\"2\"><xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\" xfId=\"0\"/>"
        "<xf numFmtId=\"0\" fontId=\"1\" fillId=\"0\" borderId=\"0\" xfId=\"0\" applyFont=\"1\"/></cellXfs>"
        "</styleSheet>";

    QZipWriter zip(path);
    if (zip.status() != QZipWriter::NoError) return "The file could not be saved.";
    zip.setCompressionPolicy(QZipWriter::AutoCompress);
    zip.addFile("[Content_Types].xml", contentTypes.toUtf8());
    zip.addFile("_rels/.rels", rels.toUtf8());
    zip.addFile("xl/workbook.xml", workbook.toUtf8());
    zip.addFile("xl/_rels/workbook.xml.rels", workbookRels.toUtf8());
    zip.addFile("xl/styles.xml", styles.toUtf8());
    zip.addFile("xl/worksheets/sheet1.xml", sheet.toUtf8());
    zip.close();
    if (zip.status() != QZipWriter::NoError) return "The file could not be saved.";
    return "";
}

QVariantList Backend::sessionNumbers(QString courseCode)
{
    QVariantList list;
    Staff* staff = dynamic_cast<Staff*>(currentUser);
    if (staff == nullptr) return list;
    for (int i = 0; i < sessionCount; i++)
    {
        if (sessions[i]->getCourseCode() == s(courseCode) && sessions[i]->getType() == staff->getSessionType())
        {
            list.append(sessions[i]->getNumber());
        }
    }
    return list;
}

QVariantList Backend::sessionRecords(QString courseCode, int number)
{
    QVariantList list;
    Staff* staff = dynamic_cast<Staff*>(currentUser);
    if (staff == nullptr) return list;
    int sIndex = findSession(s(courseCode), staff->getSessionType(), number);
    if (sIndex == -1) return list;

    for (int i = 0; i < recordCount; i++)
    {
        if (records[i]->getSessionIndex() == sIndex)
        {
            QVariantMap row;
            string id = records[i]->getStudentId();
            Student* st = findStudent(id);
            row["id"] = q(id);
            row["name"] = st ? q(st->getName()) : q(id);
            row["bonus"] = records[i]->getBonus();
            row["excused"] = records[i]->isExcused();
            row["addedLater"] = records[i]->isAddedLater();
            list.append(row);
        }
    }
    return list;
}

// The position of lecture (or section) "number" of a course that this doctor / TA teaches, or -1
static int findMySession(User* user, QString courseCode, int number)
{
    Staff* staff = dynamic_cast<Staff*>(user);
    if (staff == nullptr) return -1;
    int c = findCourse(s(courseCode));
    if (c == -1 || !courses[c]->isTaughtBy(staff->getId())) return -1;
    return findSession(s(courseCode), staff->getSessionType(), number);
}

// Students of the course who are not in this lecture yet (for the "Add a student" box)
QVariantList Backend::studentsToAdd(QString courseCode, int number, QString search)
{
    QVariantList list;
    int sIndex = findMySession(currentUser, courseCode, number);
    if (sIndex == -1) return list;
    Course* course = courses[findCourse(s(courseCode))];

    for (int i = 0; i < studentCount && list.size() < 8; i++)
    {
        if (!course->hasStudent(students[i])) continue;
        if (findRecord(sIndex, students[i]->getId()) != -1) continue;
        QString id = q(students[i]->getId());
        QString name = q(students[i]->getName());
        if (!id.contains(search.trimmed()) && !name.contains(search.trimmed(), Qt::CaseInsensitive)) continue;
        QVariantMap row;
        row["id"] = id;
        row["name"] = name;
        list.append(row);
    }
    return list;
}

QString Backend::addToLecture(QString courseCode, int number, QString studentId)
{
    int sIndex = findMySession(currentUser, courseCode, number);
    if (sIndex == -1) return "This session was not found.";
    Student* student = findStudent(s(studentId));
    if (student == nullptr) return "There is no student with this ID.";
    if (!courses[findCourse(s(courseCode))]->hasStudent(student)) return "This student does not take this course.";
    if (findRecord(sIndex, student->getId()) != -1) return "This student is already present.";
    addRecord(sIndex, student->getId());
    // Added by hand after closing: only these students can be marked excused
    if (!sessions[sIndex]->isOpen()) records[recordCount - 1]->setAddedLater(true);
    saveData();
    return "";
}

QString Backend::removeFromLecture(QString courseCode, int number, QString studentId)
{
    int sIndex = findMySession(currentUser, courseCode, number);
    if (sIndex == -1) return "This session was not found.";
    int r = findRecord(sIndex, s(studentId));
    if (r == -1) return "This student is not in the attendance.";
    deleteRecord(r);
    saveData();
    return "";
}

QString Backend::setLectureBonus(QString courseCode, int number, QString studentId, int bonus)
{
    int sIndex = findMySession(currentUser, courseCode, number);
    if (sIndex == -1) return "This session was not found.";
    int r = findRecord(sIndex, s(studentId));
    if (r == -1) return "This student is not in the attendance.";
    if (records[r]->isExcused()) return "An excused student can't get a bonus.";
    if (!records[r]->setBonus(bonus)) return "The bonus must be from 0 to 5.";
    saveData();
    return "";
}

// Excused: he was absent with an excuse. He counts as present, without a bonus
QString Backend::setExcused(QString courseCode, int number, QString studentId, bool excused)
{
    int sIndex = findMySession(currentUser, courseCode, number);
    if (sIndex == -1) return "This session was not found.";
    int r = findRecord(sIndex, s(studentId));
    if (r == -1) return "This student is not in the attendance.";
    if (!records[r]->isAddedLater()) return "Only a student added after closing can be excused.";
    records[r]->setExcused(excused);
    if (excused) records[r]->setBonus(0);
    saveData();
    return "";
}


// =============================================================
//  Admin
// =============================================================

QVariantList Backend::allCourses()
{
    QVariantList list;
    for (int i = 0; i < courseCount; i++)
    {
        Course* c = courses[i];
        User* doctor = findUser(c->getDoctorId());
        // Full names of all the TAs of the course
        QStringList taNames;
        for (QString taId : q(c->getTaIds()).split(' ', Qt::SkipEmptyParts))
        {
            User* ta = findUser(s(taId));
            taNames.append(ta ? q(ta->getName()) : taId);
        }
        QVariantMap map;
        map["code"] = q(c->getCode());
        map["name"] = q(c->getName());
        map["level"] = c->getLevel();
        map["doctor"] = doctor ? q(doctor->getName()) : q(c->getDoctorId());
        map["ta"] = taNames.join(", ");
        map["lectureTime"] = q(c->getLectureTime());
        map["sectionTime"] = q(c->getSectionTime());
        map["lectures"] = countSessions(c->getCode(), "Lecture");
        map["sections"] = countSessions(c->getCode(), "Section");
        list.append(map);
    }
    return list;
}

QVariantList Backend::staffList(QString role)
{
    QVariantList list;
    for (int i = 0; i < userCount; i++)
    {
        if (q(users[i]->getRole()) == role)
        {
            QVariantMap map;
            map["id"] = q(users[i]->getId());
            map["name"] = q(users[i]->getName());
            list.append(map);
        }
    }
    return list;
}

QString Backend::addCourse(QString code, QString name, int level, QString doctorId,
                           QString taId, QString lectureTime, QString sectionTime)
{
    if (courseCount == MAX_COURSES) return "No space for more courses.";
    if (code.trimmed().isEmpty() || code.trimmed().contains(' ')) return "Course code must be one word.";
    if (findCourse(s(code)) != -1) return "This course code already exists.";
    if (name.trimmed().isEmpty()) return "Write the course name.";
    if (level < 1 || level > 4) return "Level must be from 1 to 4.";

    User* doctor = findUser(s(doctorId));
    if (doctor == nullptr || doctor->getRole() != "Doctor") return "There is no doctor with this username.";
    User* ta = findUser(s(taId));
    if (ta == nullptr || ta->getRole() != "TA") return "There is no TA with this username.";
    if (lectureTime.trimmed().isEmpty() || sectionTime.trimmed().isEmpty()) return "Write the lecture and section times.";

    courses[courseCount] = new Course(s(code), s(name), level, s(doctorId), s(taId),
                                        s(lectureTime), s(sectionTime));
    courseCount++;
    saveData();
    return "";
}

QString Backend::deleteCourse(QString code)
{
    int index = findCourse(s(code));
    if (index == -1) return "Course not found.";

    delete courses[index];
    for (int i = index; i < courseCount - 1; i++)
    {
        courses[i] = courses[i + 1];
    }
    courseCount--;
    saveData();
    return "";
}

QVariantList Backend::allStudents(QString search)
{
    QVariantList list;
    QString text = search.trimmed().toLower();
    for (int i = 0; i < studentCount; i++)
    {
        Student* st = students[i];
        QString id = q(st->getId());
        QString name = q(st->getName());
        if (!text.isEmpty() && !id.contains(text) && !name.toLower().contains(text)) continue;

        QVariantMap map;
        map["id"] = id;
        map["name"] = name;
        map["level"] = st->getLevel();
        map["lectureGroup"] = q(st->getLectureGroup());
        map["sectionGroup"] = q(st->getSectionGroup());
        list.append(map);
    }
    return list;
}


// =============================================================
//  Numbers for the home screen
// =============================================================

QVariantMap Backend::homeStats()
{
    QVariantMap map;
    if (currentUser == nullptr) return map;

    Student* student = dynamic_cast<Student*>(currentUser);
    Staff* staff = dynamic_cast<Staff*>(currentUser);

    if (student != nullptr)
    {
        int courseNumber = 0, total = 0, attended = 0;
        for (int i = 0; i < courseCount; i++)
        {
            if (!courses[i]->hasStudent(student)) continue;
            courseNumber++;
            for (int k = 0; k < sessionCount; k++)
            {
                if (sessions[k]->getCourseCode() == courses[i]->getCode())
                {
                    total++;
                    if (findRecord(k, student->getId()) != -1) attended++;
                }
            }
        }
        map["a"] = courseNumber;
        map["b"] = attended;
        map["c"] = total == 0 ? 0 : (attended * 100) / total;
    }
    else if (staff != nullptr)
    {
        int courseNumber = 0, given = 0;
        for (int i = 0; i < courseCount; i++)
        {
            if (!courses[i]->isTaughtBy(staff->getId())) continue;
            courseNumber++;
            given += countSessions(courses[i]->getCode(), staff->getSessionType());
        }
        int present = 0;
        int s = findOpenSession(staff->getId());
        for (int i = 0; s != -1 && i < recordCount; i++)
        {
            if (records[i]->getSessionIndex() == s) present++;
        }
        map["a"] = courseNumber;
        map["b"] = given;
        map["c"] = present;
        map["open"] = (s != -1);
    }
    else
    {
        map["a"] = studentCount;
        map["b"] = courseCount;
        map["c"] = sessionCount;
    }
    return map;
}


// =============================================================
//  QR code
// =============================================================

QVariantMap Backend::qrCode(QString text)
{
    QVariantMap map;
    qrcodegen::QrCode qr = qrcodegen::QrCode::encodeText(text.toUtf8().constData(), qrcodegen::QrCode::Ecc::MEDIUM);
    int size = qr.getSize();
    QVariantList cells;
    for (int y = 0; y < size; y++)
    {
        for (int x = 0; x < size; x++)
        {
            cells.append(qr.getModule(x, y));   // true = black square
        }
    }
    map["size"] = size;
    map["cells"] = cells;
    return map;
}


// =============================================================
//  OS Demo (Operating Systems project)
//  The demo runs in a background thread (worker), so the window
//  does not freeze and the Log page shows the lines while they come.
// =============================================================

// The data the worker thread needs (set before the worker starts)
static int demoChoice = 0;
static string demoInput = "";                    // demo 1: the data for the child process
static string demoStudents[MAX_DEMO_STUDENTS];   // demo 2: students who enter the code
static int demoStudentCount = 0;
static int demoSessionIndex = -1;
static int demoPresent = 0;
static int demoAbsent = 0;
static volatile bool demoBusy = false;
static int raceWithout = -1;                     // demo 3: the two results
static int raceWith = -1;

// The worker thread: runs one demo from os_features.h
static DWORD WINAPI demoWorker(LPVOID)
{
    logMessage("GUI worker thread started");
    if (demoChoice == 1)
    {
        string result = runBonusCalculator(demoInput);
        // The child sent back "ID bonus" on every line
        istringstream lines(result);
        string id;
        int bonus;
        while (lines >> id >> bonus)
        {
            Student* st = findStudent(id);
            logMessage("Bonus: " + id + " - " + (st ? st->getName() : id) + " = " + to_string(bonus));
        }
    }
    else if (demoChoice == 2)
    {
        runAttendanceThreads(demoSessionIndex, demoStudents, demoStudentCount, demoPresent, demoAbsent);
    }
    else if (demoChoice == 3)
    {
        runRaceTest(false);
        raceWithout = attendanceCounter;
        runRaceTest(true);
        raceWith = attendanceCounter;
    }
    logMessage("GUI worker thread finished");
    demoBusy = false;
    return 0;
}

QString Backend::runOsDemo(int demo, QString courseCode)
{
    Staff* staff = dynamic_cast<Staff*>(currentUser);
    if (staff == nullptr) return "You do not teach this course.";
    if (demoBusy) return "Wait for the running demo to finish.";

    if (demo == 1)
    {
        // The same data as the console: the count, then "ID attended total" on every line
        int c = findCourse(s(courseCode));
        if (c == -1 || !courses[c]->isTaughtBy(staff->getId())) return "You do not teach this course.";
        string type = staff->getSessionType();
        int total = countSessions(courses[c]->getCode(), type);
        int count = 0;
        string data = "";
        for (int i = 0; i < studentCount; i++)
        {
            if (!courses[c]->hasStudent(students[i])) continue;
            int attended = 0;
            for (int k = 0; k < sessionCount; k++)
            {
                if (sessions[k]->getCourseCode() == courses[c]->getCode() && sessions[k]->getType() == type
                    && findRecord(k, students[i]->getId()) != -1)
                {
                    attended++;
                }
            }
            data += students[i]->getId() + " " + to_string(attended) + " " + to_string(total) + "\n";
            count++;
        }
        demoInput = to_string(count) + "\n" + data;
    }
    else if (demo == 2)
    {
        // Needs an open attendance. Up to 5 students who are not present will enter the code
        int sIndex = findOpenSession(staff->getId());
        if (sIndex == -1) return "Start an attendance first.";
        int c = findCourse(sessions[sIndex]->getCourseCode());
        if (c == -1) return "Start an attendance first.";

        demoSessionIndex = sIndex;
        demoStudentCount = 0;
        demoPresent = 0;
        demoAbsent = 0;
        for (int i = 0; i < studentCount; i++)
        {
            if (!courses[c]->hasStudent(students[i])) continue;
            if (findRecord(sIndex, students[i]->getId()) != -1)
            {
                demoPresent++;
            }
            else
            {
                demoAbsent++;
                if (demoStudentCount < 5)
                {
                    demoStudents[demoStudentCount] = students[i]->getId();
                    demoStudentCount++;
                }
            }
        }
    }
    else if (demo != 3)
    {
        return "Wrong choice.";
    }

    demoChoice = demo;
    demoBusy = true;
    HANDLE worker = CreateThread(NULL, 0, demoWorker, NULL, 0, NULL);
    if (worker == NULL)
    {
        demoBusy = false;
        return "Could not start the thread.";
    }
    CloseHandle(worker);   // the thread keeps running, we just do not need its handle
    return "";
}

bool Backend::osBusy()
{
    return demoBusy;
}

QStringList Backend::osLogLines(int from)
{
    QStringList list;
    WaitForSingleObject(logMutex, INFINITE);
    for (int i = from; i < logCount; i++)
    {
        list.append(q(logLines[i]));
    }
    ReleaseMutex(logMutex);
    return list;
}

void Backend::clearOsLog()
{
    if (!demoBusy) clearLog();
}

QVariantMap Backend::raceResult()
{
    QVariantMap map;
    map["without"] = raceWithout;
    map["with"] = raceWith;
    map["expected"] = RACE_THREADS * RACE_LOOPS;
    return map;
}
