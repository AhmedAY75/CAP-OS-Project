#include <windows.h>
#include <sstream>
#include "../core/cap.h"
#include "../os/os_features.h"

int readNumber()
{
    int number;
    cin >> number;
    while (cin.fail())
    {
        cin.clear();
        cin.ignore(1000, '\n');
        cout << "Please enter a number: ";
        cin >> number;
    }
    return number;
}

string readLine()
{
    string text;
    getline(cin, text);
    while (text == "")
    {
        getline(cin, text);
    }
    return text;
}

bool changePassword(User* user)
{
    string newPassword, confirm;
    cout << "New password: ";
    cin >> newPassword;
    cout << "Confirm new password: ";
    cin >> confirm;

    if (newPassword != confirm)
    {
        cout << "The two passwords are not the same." << endl;
        return false;
    }

    if (!user->setPassword(newPassword))
    {
        cout << "Password must be at least 4 characters (and not your ID)." << endl;
        return false;
    }

    cout << "Password changed." << endl;
    return true;
}

void changePasswordFromMenu(User* user)
{
    string oldPassword;
    cout << "Old password: ";
    cin >> oldPassword;
    if (!user->checkPassword(oldPassword))
    {
        cout << "Wrong password." << endl;
        return;
    }
    changePassword(user);
}

void showCourses()
{
    if (courseCount == 0)
    {
        cout << "No courses yet." << endl;
        return;
    }
    for (int i = 0; i < courseCount; i++)
    {
        Course* c = courses[i];
        cout << c->getCode() << " - " << c->getName() << " (Level " << c->getLevel() << ")" << endl;
        cout << "   Doctor: " << c->getDoctorId() << "   TAs: " << c->getTaIds() << endl;
        cout << "   Lectures: " << c->getLectureTime() << endl;
        cout << "   Sections: " << c->getSectionTime() << endl;
    }
}

void addCourse()
{
    if (courseCount == MAX_COURSES)
    {
        cout << "No space for more courses." << endl;
        return;
    }

    string code;
    cout << "Course code (one word, e.g. SE201): ";
    cin >> code;
    if (findCourse(code) != -1)
    {
        cout << "This course code already exists." << endl;
        return;
    }

    cout << "Course name: ";
    string name = readLine();

    cout << "Level (1-4): ";
    int level = readNumber();
    if (level < 1 || level > 4)
    {
        cout << "Level must be from 1 to 4." << endl;
        return;
    }

    string doctorId;
    cout << "Doctor username: ";
    cin >> doctorId;
    User* doctor = findUser(doctorId);
    if (doctor == nullptr || doctor->getRole() != "Doctor")
    {
        cout << "There is no doctor with this username." << endl;
        return;
    }

    string taId;
    cout << "TA username: ";
    cin >> taId;
    User* ta = findUser(taId);
    if (ta == nullptr || ta->getRole() != "TA")
    {
        cout << "There is no TA with this username." << endl;
        return;
    }

    cout << "Lecture day and time (e.g. Sunday 10:00): ";
    string lectureTime = readLine();
    cout << "Section day and time (e.g. Monday 12:00): ";
    string sectionTime = readLine();

    courses[courseCount] = new Course(code, name, level, doctorId, taId, lectureTime, sectionTime);
    courseCount++;
    cout << "Course added." << endl;
}

void deleteCourse()
{
    string code;
    cout << "Course code to delete: ";
    cin >> code;
    int index = findCourse(code);
    if (index == -1)
    {
        cout << "Course not found." << endl;
        return;
    }

    delete courses[index];
    for (int i = index; i < courseCount - 1; i++)
    {
        courses[i] = courses[i + 1];
    }
    courseCount--;
    cout << "Course deleted." << endl;
}

void staffReport()
{
    if (courseCount == 0)
    {
        cout << "No courses yet." << endl;
        return;
    }
    for (int i = 0; i < courseCount; i++)
    {
        Course* c = courses[i];
        cout << c->getCode() << " - " << c->getName() << endl;
        cout << "   Doctor " << findUser(c->getDoctorId())->getName() << ": "
             << countSessions(c->getCode(), "Lecture") << " lectures given" << endl;
        cout << "   TAs (" << c->getTaIds() << "): "
             << countSessions(c->getCode(), "Section") << " sections given" << endl;
    }
}

void showStudents()
{
    for (int i = 0; i < studentCount; i++)
    {
        cout << students[i]->getId() << " - " << students[i]->getName()
             << " (Level " << students[i]->getLevel() << ")" << endl;
    }
}

void Admin::showMenu()
{
    int choice = -1;
    while (choice != 0)
    {
        cout << endl << "===== Admin Menu =====" << endl;
        cout << "1. Show courses" << endl;
        cout << "2. Add course" << endl;
        cout << "3. Delete course" << endl;
        cout << "4. Doctors and TAs attendance" << endl;
        cout << "5. Show students" << endl;
        cout << "6. Change password" << endl;
        cout << "0. Logout" << endl;
        cout << "Choice: ";
        choice = readNumber();

        if (choice == 1) showCourses();
        else if (choice == 2) addCourse();
        else if (choice == 3) deleteCourse();
        else if (choice == 4) staffReport();
        else if (choice == 5) showStudents();
        else if (choice == 6) changePasswordFromMenu(this);
        else if (choice != 0) cout << "Wrong choice." << endl;

        saveData();
    }
}

void showMyCourses(Staff* staff)
{
    bool found = false;
    for (int i = 0; i < courseCount; i++)
    {
        if (courses[i]->isTaughtBy(staff->getId()))
        {
            cout << courses[i]->getCode() << " - " << courses[i]->getName() << endl;
            found = true;
        }
    }
    if (!found)
    {
        cout << "You have no courses." << endl;
    }
}

int askForMyCourse(Staff* staff)
{
    string code;
    cout << "Course code: ";
    cin >> code;
    int index = findCourse(code);
    if (index == -1 || !courses[index]->isTaughtBy(staff->getId()))
    {
        cout << "You do not teach this course." << endl;
        return -1;
    }
    return index;
}

void startAttendance(Staff* staff)
{
    if (findOpenSession(staff->getId()) != -1)
    {
        cout << "Close the open attendance first." << endl;
        return;
    }
    if (sessionCount == MAX_SESSIONS)
    {
        cout << "No space for more sessions." << endl;
        return;
    }

    int courseIndex = askForMyCourse(staff);
    if (courseIndex == -1)
    {
        return;
    }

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
    string courseCode = courses[courseIndex]->getCode();
    int number = countSessions(courseCode, type) + 1;

    sessions[sessionCount] = new Session(courseCode, type, number, code, staff->getId());
    sessionCount++;

    cout << endl;
    cout << "*******************************" << endl;
    cout << "   " << courseCode << " - " << type << " " << number << endl;
    cout << "   ATTENDANCE CODE:  " << code << endl;
    cout << "*******************************" << endl;
}

void showOpenSession(Staff* staff)
{
    int s = findOpenSession(staff->getId());
    if (s == -1)
    {
        cout << "There is no open attendance." << endl;
        return;
    }

    cout << sessions[s]->getCourseCode() << " - " << sessions[s]->getType() << " "
         << sessions[s]->getNumber() << "   (code " << sessions[s]->getCode() << ")" << endl;

    int count = 0;
    for (int i = 0; i < recordCount; i++)
    {
        if (records[i]->getSessionIndex() == s)
        {
            string id = records[i]->getStudentId();
            cout << "   " << id << " - " << findStudent(id)->getName() << endl;
            count++;
        }
    }
    cout << "Total present: " << count << endl;
}

void addStudentToSession(Staff* staff)
{
    int s = findOpenSession(staff->getId());
    if (s == -1)
    {
        cout << "There is no open attendance." << endl;
        return;
    }

    string id;
    cout << "Student ID: ";
    cin >> id;
    if (findStudent(id) == nullptr)
    {
        cout << "There is no student with this ID." << endl;
        return;
    }
    if (findRecord(s, id) != -1)
    {
        cout << "This student is already present." << endl;
        return;
    }

    addRecord(s, id);
    cout << "Student added." << endl;
}

void removeStudentFromSession(Staff* staff)
{
    int s = findOpenSession(staff->getId());
    if (s == -1)
    {
        cout << "There is no open attendance." << endl;
        return;
    }

    string id;
    cout << "Student ID: ";
    cin >> id;
    int r = findRecord(s, id);
    if (r == -1)
    {
        cout << "This student is not in the attendance." << endl;
        return;
    }

    deleteRecord(r);
    cout << "Student removed." << endl;
}

void closeAttendance(Staff* staff)
{
    int s = findOpenSession(staff->getId());
    if (s == -1)
    {
        cout << "There is no open attendance." << endl;
        return;
    }
    sessions[s]->close();
    cout << "Attendance closed." << endl;
}

void courseReport(Staff* staff)
{
    int courseIndex = askForMyCourse(staff);
    if (courseIndex == -1)
    {
        return;
    }

    Course* course = courses[courseIndex];
    string type = staff->getSessionType();
    int total = countSessions(course->getCode(), type);
    cout << course->getName() << " - " << total << " " << type << "s given" << endl;

    for (int i = 0; i < studentCount; i++)
    {
        if (!course->hasStudent(students[i]))
        {
            continue;
        }

        int attended = 0;
        for (int s = 0; s < sessionCount; s++)
        {
            if (sessions[s]->getCourseCode() == course->getCode() && sessions[s]->getType() == type
                && findRecord(s, students[i]->getId()) != -1)
            {
                attended++;
            }
        }
        cout << "   " << students[i]->getId() << " - " << students[i]->getName()
             << ": " << attended << " of " << total << endl;
    }
}

void editGrade(Staff* staff)
{
    int courseIndex = askForMyCourse(staff);
    if (courseIndex == -1)
    {
        return;
    }

    string type = staff->getSessionType();
    cout << type << " number: ";
    int number = readNumber();
    int s = findSession(courses[courseIndex]->getCode(), type, number);
    if (s == -1)
    {
        cout << "This " << type << " was not found." << endl;
        return;
    }

    string id;
    cout << "Student ID: ";
    cin >> id;
    int r = findRecord(s, id);
    if (r == -1)
    {
        cout << "This student did not attend this " << type << "." << endl;
        return;
    }

    cout << "Current grade: " << records[r]->getGrade() << endl;
    cout << "New grade (0-5): ";
    int grade = readNumber();
    if (!records[r]->setGrade(grade))
    {
        cout << "The grade must be from 0 to 5." << endl;
        return;
    }
    cout << "Grade changed." << endl;
}

void bonusProcessDemo(Staff* staff)
{
    int courseIndex = askForMyCourse(staff);
    if (courseIndex == -1)
    {
        return;
    }

    Course* course = courses[courseIndex];
    string type = staff->getSessionType();
    int total = countSessions(course->getCode(), type);

    int count = 0;
    for (int i = 0; i < studentCount; i++)
    {
        if (course->hasStudent(students[i])) count++;
    }

    string data = to_string(count) + "\n";
    for (int i = 0; i < studentCount; i++)
    {
        if (!course->hasStudent(students[i]))
        {
            continue;
        }
        int attended = 0;
        for (int s = 0; s < sessionCount; s++)
        {
            if (sessions[s]->getCourseCode() == course->getCode() && sessions[s]->getType() == type
                && findRecord(s, students[i]->getId()) != -1)
            {
                attended++;
            }
        }
        data += students[i]->getId() + " " + to_string(attended) + " " + to_string(total) + "\n";
    }

    string result = runBonusCalculator(data);
    if (result == "")
    {
        cout << "No results from BonusCalculator.exe" << endl;
        return;
    }

    cout << endl << "Attendance bonus (0-5) calculated by the child process:" << endl;
    istringstream lines(result);
    string id;
    int bonus;
    while (lines >> id >> bonus)
    {
        cout << "   " << id << " - " << findStudent(id)->getName() << ": " << bonus << endl;
    }
}

void attendanceThreadsDemo(Staff* staff)
{
    int s = findOpenSession(staff->getId());
    if (s == -1)
    {
        cout << "Start an attendance first (choice 2 in your menu)." << endl;
        return;
    }
    int c = findCourse(sessions[s]->getCourseCode());

    string ids[MAX_DEMO_STUDENTS];
    int idCount = 0;
    int present = 0;
    int absent = 0;
    for (int i = 0; i < studentCount; i++)
    {
        if (!courses[c]->hasStudent(students[i]))
        {
            continue;
        }
        if (findRecord(s, students[i]->getId()) != -1)
        {
            present++;
        }
        else
        {
            absent++;
            if (idCount < 5)
            {
                ids[idCount] = students[i]->getId();
                idCount++;
            }
        }
    }

    cout << idCount << " students will enter the code of " << sessions[s]->getCourseCode()
         << " " << sessions[s]->getType() << " " << sessions[s]->getNumber() << endl;
    runAttendanceThreads(s, ids, idCount, present, absent);
}

void raceConditionDemo()
{
    runRaceTest(false);
    cout << endl;
    runRaceTest(true);
}

void osDemoMenu(Staff* staff)
{
    int choice = -1;
    while (choice != 0)
    {
        cout << endl << "===== OS Demo =====" << endl;
        cout << "1. Bonus calculator (child process + pipes)" << endl;
        cout << "2. Attendance threads (2 threads + mutex)" << endl;
        cout << "3. Race condition test (without / with mutex)" << endl;
        cout << "0. Back" << endl;
        cout << "Choice: ";
        choice = readNumber();

        if (choice == 1) bonusProcessDemo(staff);
        else if (choice == 2) attendanceThreadsDemo(staff);
        else if (choice == 3) raceConditionDemo();
        else if (choice != 0) cout << "Wrong choice." << endl;
    }
}

void Staff::showMenu()
{
    int choice = -1;
    while (choice != 0)
    {
        cout << endl << "===== " << getRole() << " Menu (" << getSessionType() << "s) =====" << endl;
        cout << "1. My courses" << endl;
        cout << "2. Start attendance" << endl;
        cout << "3. Show students in the open attendance" << endl;
        cout << "4. Add a student to the open attendance" << endl;
        cout << "5. Remove a student from the open attendance" << endl;
        cout << "6. Close attendance" << endl;
        cout << "7. Course attendance report" << endl;
        cout << "8. Edit attendance grade" << endl;
        cout << "9. Change password" << endl;
        cout << "10. OS Demo" << endl;
        cout << "0. Logout" << endl;
        cout << "Choice: ";
        choice = readNumber();

        if (choice == 1) showMyCourses(this);
        else if (choice == 2) startAttendance(this);
        else if (choice == 3) showOpenSession(this);
        else if (choice == 4) addStudentToSession(this);
        else if (choice == 5) removeStudentFromSession(this);
        else if (choice == 6) closeAttendance(this);
        else if (choice == 7) courseReport(this);
        else if (choice == 8) editGrade(this);
        else if (choice == 9) changePasswordFromMenu(this);
        else if (choice == 10) osDemoMenu(this);
        else if (choice != 0) cout << "Wrong choice." << endl;

        saveData();
    }
}

void enterAttendanceCode(Student* student)
{
    cout << "Enter the 4-digit code: ";
    int code = readNumber();

    for (int i = 0; i < sessionCount; i++)
    {
        if (sessions[i]->isOpen() && sessions[i]->getCode() == code)
        {
            int c = findCourse(sessions[i]->getCourseCode());
            if (c == -1 || !courses[c]->hasStudent(student))
            {
                continue;
            }
            if (findRecord(i, student->getId()) != -1)
            {
                cout << "You are already present." << endl;
                return;
            }
            addRecord(i, student->getId());
            cout << "Attendance recorded: " << courses[c]->getName() << " - "
                 << sessions[i]->getType() << " " << sessions[i]->getNumber() << endl;
            return;
        }
    }
    cout << "Wrong code, or the attendance is closed." << endl;
}

void showTypeAttendance(Student* student, string courseCode, string type)
{
    int total = 0;
    int attended = 0;
    for (int i = 0; i < sessionCount; i++)
    {
        if (sessions[i]->getCourseCode() == courseCode && sessions[i]->getType() == type)
        {
            total++;
            int r = findRecord(i, student->getId());
            if (r != -1)
            {
                attended++;
                cout << "      " << type << " " << sessions[i]->getNumber()
                     << ": Present (grade " << records[r]->getGrade() << ")" << endl;
            }
            else
            {
                cout << "      " << type << " " << sessions[i]->getNumber() << ": Absent" << endl;
            }
        }
    }
    cout << "   " << type << "s attended: " << attended << " of " << total << endl;
}

void showMyAttendance(Student* student)
{
    bool found = false;
    for (int i = 0; i < courseCount; i++)
    {
        if (courses[i]->hasStudent(student))
        {
            cout << endl << courses[i]->getCode() << " - " << courses[i]->getName() << endl;
            showTypeAttendance(student, courses[i]->getCode(), "Lecture");
            showTypeAttendance(student, courses[i]->getCode(), "Section");
            found = true;
        }
    }
    if (!found)
    {
        cout << "You have no courses." << endl;
    }
}

void showWarnings(Student* student)
{
    for (int i = 0; i < courseCount; i++)
    {
        if (!courses[i]->hasStudent(student))
        {
            continue;
        }
        int lectures = countAbsences(student->getId(), courses[i]->getCode(), "Lecture");
        int sections = countAbsences(student->getId(), courses[i]->getCode(), "Section");
        if (lectures >= WARNING_ABSENCES)
        {
            cout << "!!! WARNING: you missed " << lectures << " lectures in " << courses[i]->getName() << endl;
        }
        if (sections >= WARNING_ABSENCES)
        {
            cout << "!!! WARNING: you missed " << sections << " sections in " << courses[i]->getName() << endl;
        }
    }
}

void Student::showMenu()
{
    showWarnings(this);

    int choice = -1;
    while (choice != 0)
    {
        cout << endl << "===== Student Menu =====" << endl;
        cout << "1. Enter attendance code" << endl;
        cout << "2. My attendance" << endl;
        cout << "3. My profile" << endl;
        cout << "4. Change password" << endl;
        cout << "0. Logout" << endl;
        cout << "Choice: ";
        choice = readNumber();

        if (choice == 1) enterAttendanceCode(this);
        else if (choice == 2) showMyAttendance(this);
        else if (choice == 3)
        {
            cout << "ID: " << getId() << endl;
            cout << "Name: " << getName() << endl;
            cout << "College: " << college << endl;
            cout << "Major: " << major << endl;
            cout << "Level: " << level << endl;
            cout << "Lecture group: " << lectureGroup << endl;
            cout << "Section group: " << sectionGroup << endl;
        }
        else if (choice == 4) changePasswordFromMenu(this);
        else if (choice != 0) cout << "Wrong choice." << endl;

        saveData();
    }
}

int main()
{
    srand((unsigned int)time(0));

    if (!loadUsers())
    {
        users[userCount] = new Admin("admin", "System Admin", "admin");
        userCount++;

        loadStaffFile();

        if (!loadStudentsFile())
        {
            cout << "students.csv was not found. There are no students." << endl;
        }
    }

    if (!loadCourses())
    {
        loadCoursesFile();
    }

    loadSessions();
    loadRecords();

    while (true)
    {
        cout << endl << "========== CAP - Login ==========" << endl;
        string id, password;
        cout << "Username or ID (0 to exit): ";
        cin >> id;
        if (id == "0")
        {
            break;
        }
        cout << "Password: ";
        cin >> password;

        User* user = findUser(id);
        if (user == nullptr || !user->checkPassword(password))
        {
            cout << "Wrong username or password." << endl;
            continue;
        }

        if (user->mustChangePassword())
        {
            cout << "This is your first login. You must change your password." << endl;
            while (!changePassword(user))
            {
            }
            saveData();
        }

        cout << "Welcome " << user->getName() << " (" << user->getRole() << ")" << endl;

        user->showMenu();
    }

    for (int i = 0; i < userCount; i++) delete users[i];
    for (int i = 0; i < courseCount; i++) delete courses[i];
    for (int i = 0; i < sessionCount; i++) delete sessions[i];
    for (int i = 0; i < recordCount; i++) delete records[i];

    return 0;
}
