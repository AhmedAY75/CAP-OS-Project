#ifndef CAP_H
#define CAP_H

#include <iostream>
#include <fstream>
#include <string>
#include <cstdlib>
#include <ctime>
using namespace std;

class User
{
private:
    string id;
    string name;
    string password;

public:
    User(string id, string name, string password)
    {
        this->id = id;
        this->name = name;
        this->password = password;
    }

    virtual ~User() {}

    string getId() { return id; }
    string getName() { return name; }

    bool checkPassword(string enteredPassword)
    {
        return enteredPassword == password;
    }

    virtual bool setPassword(string newPassword)
    {
        if (newPassword.length() < 4)
        {
            return false;
        }
        password = newPassword;
        return true;
    }

    virtual bool mustChangePassword() { return false; }

    virtual void save(ofstream& file)
    {
        file << getRole() << endl;
        file << id << endl;
        file << name << endl;
        file << password << endl;
    }

    virtual string getRole() = 0;
    virtual void showMenu() = 0;
};

class Student : public User
{
private:
    string college;
    string major;
    int level;
    string lectureGroup;
    string sectionGroup;

public:
    Student(string id, string name, string college, string major, int level,
            string lectureGroup, string sectionGroup) : User(id, name, id)
    {
        this->college = college;
        this->major = major;
        this->level = level;
        this->lectureGroup = lectureGroup;
        this->sectionGroup = sectionGroup;
    }

    string getCollege() { return college; }
    string getMajor() { return major; }
    int getLevel() { return level; }
    string getLectureGroup() { return lectureGroup; }
    string getSectionGroup() { return sectionGroup; }

    string getRole() { return "Student"; }

    bool mustChangePassword() { return checkPassword(getId()); }

    bool setPassword(string newPassword)
    {
        if (newPassword == getId())
        {
            return false;
        }
        return User::setPassword(newPassword);
    }

    void save(ofstream& file)
    {
        User::save(file);
        file << college << endl;
        file << major << endl;
        file << level << endl;
        file << lectureGroup << endl;
        file << sectionGroup << endl;
    }

    void showMenu();
};

class Staff : public User
{
public:
    Staff(string id, string name, string password) : User(id, name, password) {}

    virtual string getSessionType() = 0;

    void showMenu();
};

class Doctor : public Staff
{
public:
    Doctor(string id, string name, string password) : Staff(id, name, password) {}

    string getRole() { return "Doctor"; }
    string getSessionType() { return "Lecture"; }
};

class TeachingAssistant : public Staff
{
public:
    TeachingAssistant(string id, string name, string password) : Staff(id, name, password) {}

    string getRole() { return "TA"; }
    string getSessionType() { return "Section"; }
};

class Admin : public User
{
public:
    Admin(string id, string name, string password) : User(id, name, password) {}

    string getRole() { return "Admin"; }

    void showMenu();
};

class Course
{
private:
    string code;
    string name;
    int level;
    string doctorId;
    string taIds;
    string lectureTime;
    string sectionTime;

public:
    Course(string code, string name, int level, string doctorId, string taIds,
           string lectureTime, string sectionTime)
    {
        this->code = code;
        this->name = name;
        this->level = level;
        this->doctorId = doctorId;
        this->taIds = taIds;
        this->lectureTime = lectureTime;
        this->sectionTime = sectionTime;
    }

    string getCode() { return code; }
    string getName() { return name; }
    int getLevel() { return level; }
    string getDoctorId() { return doctorId; }
    string getTaIds() { return taIds; }
    string getLectureTime() { return lectureTime; }
    string getSectionTime() { return sectionTime; }

    bool isTaughtBy(string staffId)
    {
        if (staffId == doctorId)
        {
            return true;
        }
        string list = " " + taIds + " ";
        return list.find(" " + staffId + " ") != string::npos;
    }

    bool hasStudent(Student* student)
    {
        return lectureTime.find(student->getLectureGroup() + ":") != string::npos
            || sectionTime.find(student->getSectionGroup() + ":") != string::npos;
    }
};

class Session
{
private:
    string courseCode;
    string type;
    int number;
    int code;
    string staffId;
    bool open;

public:
    Session(string courseCode, string type, int number, int code, string staffId)
    {
        this->courseCode = courseCode;
        this->type = type;
        this->number = number;
        this->code = code;
        this->staffId = staffId;
        open = true;
    }

    string getCourseCode() { return courseCode; }
    string getType() { return type; }
    int getNumber() { return number; }
    int getCode() { return code; }
    string getStaffId() { return staffId; }
    bool isOpen() { return open; }

    void close() { open = false; }
};

class Attendance
{
private:
    int sessionIndex;
    string studentId;
    int grade;
    int bonus;
    bool excused;
    bool addedLater;

public:
    Attendance(int sessionIndex, string studentId)
    {
        this->sessionIndex = sessionIndex;
        this->studentId = studentId;
        grade = 1;
        bonus = 0;
        excused = false;
        addedLater = false;
    }

    int getSessionIndex() { return sessionIndex; }
    string getStudentId() { return studentId; }
    int getGrade() { return grade; }
    int getBonus() { return bonus; }
    bool isExcused() { return excused; }
    bool isAddedLater() { return addedLater; }

    void setExcused(bool value) { excused = value; }
    void setAddedLater(bool value) { addedLater = value; }

    bool setBonus(int newBonus)
    {
        if (newBonus < 0 || newBonus > 5)
        {
            return false;
        }
        bonus = newBonus;
        return true;
    }

    bool setGrade(int newGrade)
    {
        if (newGrade < 0 || newGrade > 5)
        {
            return false;
        }
        grade = newGrade;
        return true;
    }
};

const int MAX_USERS = 1000;
const int MAX_COURSES = 100;
const int MAX_SESSIONS = 1000;
const int MAX_RECORDS = 10000;
const int WARNING_ABSENCES = 4;

User* users[MAX_USERS];
int userCount = 0;

Student* students[MAX_USERS];
int studentCount = 0;

Course* courses[MAX_COURSES];
int courseCount = 0;

Session* sessions[MAX_SESSIONS];
int sessionCount = 0;

Attendance* records[MAX_RECORDS];
int recordCount = 0;

void addStudent(string id, string name, string college, string major, int level,
                string lectureGroup, string sectionGroup)
{
    if (userCount == MAX_USERS)
    {
        cout << "No space for more students." << endl;
        return;
    }
    Student* student = new Student(id, name, college, major, level, lectureGroup, sectionGroup);
    users[userCount] = student;
    userCount++;
    students[studentCount] = student;
    studentCount++;
}

User* findUser(string id)
{
    for (int i = 0; i < userCount; i++)
    {
        if (users[i]->getId() == id)
        {
            return users[i];
        }
    }
    return nullptr;
}

Student* findStudent(string id)
{
    for (int i = 0; i < studentCount; i++)
    {
        if (students[i]->getId() == id)
        {
            return students[i];
        }
    }
    return nullptr;
}

int findCourse(string code)
{
    for (int i = 0; i < courseCount; i++)
    {
        if (courses[i]->getCode() == code)
        {
            return i;
        }
    }
    return -1;
}

int findSession(string courseCode, string type, int number)
{
    for (int i = 0; i < sessionCount; i++)
    {
        if (sessions[i]->getCourseCode() == courseCode && sessions[i]->getType() == type
            && sessions[i]->getNumber() == number)
        {
            return i;
        }
    }
    return -1;
}

int findOpenSession(string staffId)
{
    for (int i = 0; i < sessionCount; i++)
    {
        if (sessions[i]->getStaffId() == staffId && sessions[i]->isOpen())
        {
            return i;
        }
    }
    return -1;
}

int findRecord(int sessionIndex, string studentId)
{
    for (int i = 0; i < recordCount; i++)
    {
        if (records[i]->getSessionIndex() == sessionIndex && records[i]->getStudentId() == studentId)
        {
            return i;
        }
    }
    return -1;
}

int countSessions(string courseCode, string type)
{
    int count = 0;
    for (int i = 0; i < sessionCount; i++)
    {
        if (sessions[i]->getCourseCode() == courseCode && sessions[i]->getType() == type)
        {
            count++;
        }
    }
    return count;
}

int countAbsences(string studentId, string courseCode, string type)
{
    int count = 0;
    for (int i = 0; i < sessionCount; i++)
    {
        if (sessions[i]->getCourseCode() == courseCode && sessions[i]->getType() == type
            && !sessions[i]->isOpen() && findRecord(i, studentId) == -1)
        {
            count++;
        }
    }
    return count;
}

void addRecord(int sessionIndex, string studentId)
{
    if (recordCount == MAX_RECORDS)
    {
        cout << "No space for more attendance records." << endl;
        return;
    }
    records[recordCount] = new Attendance(sessionIndex, studentId);
    recordCount++;
}

void deleteRecord(int index)
{
    delete records[index];
    for (int i = index; i < recordCount - 1; i++)
    {
        records[i] = records[i + 1];
    }
    recordCount--;
}

void saveUsers()
{
    ofstream file("users.txt");
    file << userCount << endl;
    for (int i = 0; i < userCount; i++)
    {
        users[i]->save(file);
    }
    file.close();
}

void saveCourses()
{
    ofstream file("courses.txt");
    file << courseCount << endl;
    for (int i = 0; i < courseCount; i++)
    {
        file << courses[i]->getCode() << endl;
        file << courses[i]->getName() << endl;
        file << courses[i]->getLevel() << endl;
        file << courses[i]->getDoctorId() << endl;
        file << courses[i]->getTaIds() << endl;
        file << courses[i]->getLectureTime() << endl;
        file << courses[i]->getSectionTime() << endl;
    }
    file.close();
}

void saveSessions()
{
    ofstream file("sessions.txt");
    file << sessionCount << endl;
    for (int i = 0; i < sessionCount; i++)
    {
        file << sessions[i]->getCourseCode() << endl;
        file << sessions[i]->getType() << endl;
        file << sessions[i]->getNumber() << endl;
        file << sessions[i]->getCode() << endl;
        file << sessions[i]->getStaffId() << endl;
        file << sessions[i]->isOpen() << endl;
    }
    file.close();
}

void saveRecords()
{
    ofstream file("records.txt");
    file << recordCount << endl;
    for (int i = 0; i < recordCount; i++)
    {
        file << records[i]->getSessionIndex() << endl;
        file << records[i]->getStudentId() << endl;
        file << records[i]->getGrade() << endl;
        file << records[i]->getBonus() << endl;
        file << records[i]->isExcused() << endl;
        file << records[i]->isAddedLater() << endl;
    }
    file.close();
}

void saveData()
{
    saveUsers();
    saveCourses();
    saveSessions();
    saveRecords();
}

bool loadUsers()
{
    ifstream file("users.txt");
    if (!file)
    {
        return false;
    }

    int count;
    file >> count;
    file.ignore(1000, '\n');

    for (int i = 0; i < count; i++)
    {
        string role, id, name, password;
        getline(file, role);
        getline(file, id);
        getline(file, name);
        getline(file, password);

        if (role == "Student")
        {
            string college, major, lectureGroup, sectionGroup;
            int level;
            getline(file, college);
            getline(file, major);
            file >> level;
            file.ignore(1000, '\n');
            getline(file, lectureGroup);
            getline(file, sectionGroup);
            addStudent(id, name, college, major, level, lectureGroup, sectionGroup);
            if (password != id)
            {
                students[studentCount - 1]->setPassword(password);
            }
        }
        else
        {
            if (role == "Admin") users[userCount] = new Admin(id, name, password);
            else if (role == "Doctor") users[userCount] = new Doctor(id, name, password);
            else users[userCount] = new TeachingAssistant(id, name, password);
            userCount++;
        }
    }
    file.close();
    return true;
}

bool loadStudentsFile()
{
    ifstream file("students.csv");
    if (!file)
    {
        return false;
    }

    string id, name, college, major, lectureGroup, sectionGroup;
    int level;
    while (getline(file, id, ','))
    {
        getline(file, name, ',');
        getline(file, college, ',');
        getline(file, major, ',');
        file >> level;
        file.ignore(1000, ',');
        getline(file, lectureGroup, ',');
        getline(file, sectionGroup);
        addStudent(id, name, college, major, level, lectureGroup, sectionGroup);
    }
    file.close();
    return true;
}

bool loadCourses()
{
    ifstream file("courses.txt");
    if (!file)
    {
        return false;
    }

    int count;
    file >> count;
    file.ignore(1000, '\n');

    for (int i = 0; i < count; i++)
    {
        string code, name, doctorId, taIds, lectureTime, sectionTime;
        int level;
        getline(file, code);
        getline(file, name);
        file >> level;
        file.ignore(1000, '\n');
        getline(file, doctorId);
        getline(file, taIds);
        getline(file, lectureTime);
        getline(file, sectionTime);

        courses[courseCount] = new Course(code, name, level, doctorId, taIds, lectureTime, sectionTime);
        courseCount++;
    }
    file.close();
    return true;
}

void loadStaffFile()
{
    ifstream file("staff.csv");
    if (!file)
    {
        return;
    }

    string role, id, name;
    while (getline(file, role, ','))
    {
        getline(file, id, ',');
        getline(file, name);
        if (userCount == MAX_USERS)
        {
            break;
        }
        if (role == "Doctor") users[userCount] = new Doctor(id, name, "1234");
        else users[userCount] = new TeachingAssistant(id, name, "1234");
        userCount++;
    }
    file.close();
}

void loadCoursesFile()
{
    ifstream file("courses.csv");
    if (!file)
    {
        return;
    }

    string code, name, doctorId, taIds, lectureTime, sectionTime;
    int level;
    while (getline(file, code, ','))
    {
        getline(file, name, ',');
        file >> level;
        file.ignore(1000, ',');
        getline(file, doctorId, ',');
        getline(file, taIds, ',');
        getline(file, lectureTime, ',');
        getline(file, sectionTime);
        if (courseCount == MAX_COURSES)
        {
            break;
        }
        courses[courseCount] = new Course(code, name, level, doctorId, taIds, lectureTime, sectionTime);
        courseCount++;
    }
    file.close();
}

void loadSessions()
{
    ifstream file("sessions.txt");
    if (!file)
    {
        return;
    }

    int count;
    file >> count;
    file.ignore(1000, '\n');

    for (int i = 0; i < count; i++)
    {
        string courseCode, type, staffId;
        int number, code, open;
        getline(file, courseCode);
        getline(file, type);
        file >> number >> code;
        file.ignore(1000, '\n');
        getline(file, staffId);
        file >> open;
        file.ignore(1000, '\n');

        sessions[sessionCount] = new Session(courseCode, type, number, code, staffId);
        if (open == 0)
        {
            sessions[sessionCount]->close();
        }
        sessionCount++;
    }
    file.close();
}

void loadRecords()
{
    ifstream file("records.txt");
    if (!file)
    {
        return;
    }

    int count;
    file >> count;
    file.ignore(1000, '\n');

    for (int i = 0; i < count; i++)
    {
        int sessionIndex, grade, bonus, excused, addedLater;
        string studentId;
        file >> sessionIndex;
        file.ignore(1000, '\n');
        getline(file, studentId);
        file >> grade >> bonus >> excused >> addedLater;
        file.ignore(1000, '\n');

        addRecord(sessionIndex, studentId);
        records[recordCount - 1]->setGrade(grade);
        records[recordCount - 1]->setBonus(bonus);
        records[recordCount - 1]->setExcused(excused == 1);
        records[recordCount - 1]->setAddedLater(addedLater == 1);
    }
    file.close();
}

#endif
