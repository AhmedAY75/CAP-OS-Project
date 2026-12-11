#ifndef OS_FEATURES_H
#define OS_FEATURES_H

#include <windows.h>
#include <cstdio>
#include <string>
using namespace std;

const int MAX_LOG_LINES = 5000;
string logLines[MAX_LOG_LINES];
int logCount = 0;
HANDLE logMutex = CreateMutexA(NULL, FALSE, NULL);

void logMessage(string text)
{
    string line = "[PID " + to_string(GetCurrentProcessId())
                + " | TID " + to_string(GetCurrentThreadId()) + "] " + text;
    printf("%s\n", line.c_str());

    WaitForSingleObject(logMutex, INFINITE);
    if (logCount < MAX_LOG_LINES)
    {
        logLines[logCount] = line;
        logCount++;
    }
    ReleaseMutex(logMutex);
}

void clearLog()
{
    WaitForSingleObject(logMutex, INFINITE);
    logCount = 0;
    ReleaseMutex(logMutex);
}

string getChildPath()
{
    char path[MAX_PATH];
    GetModuleFileNameA(NULL, path, MAX_PATH);
    string folder = path;
    folder = folder.substr(0, folder.find_last_of('\\') + 1);
    return folder + "BonusCalculator.exe";
}

string runBonusCalculator(string inputData)
{
    SECURITY_ATTRIBUTES security;
    security.nLength = sizeof(SECURITY_ATTRIBUTES);
    security.bInheritHandle = TRUE;
    security.lpSecurityDescriptor = NULL;

    HANDLE childInRead, childInWrite;
    CreatePipe(&childInRead, &childInWrite, &security, 65536);
    HANDLE childOutRead, childOutWrite;
    CreatePipe(&childOutRead, &childOutWrite, &security, 65536);
    logMessage("Parent: created 2 pipes (parent -> child, child -> parent)");

    SetHandleInformation(childInWrite, HANDLE_FLAG_INHERIT, 0);
    SetHandleInformation(childOutRead, HANDLE_FLAG_INHERIT, 0);

    STARTUPINFOA startup;
    ZeroMemory(&startup, sizeof(startup));
    startup.cb = sizeof(startup);
    startup.dwFlags = STARTF_USESTDHANDLES;
    startup.hStdInput = childInRead;
    startup.hStdOutput = childOutWrite;
    startup.hStdError = GetStdHandle(STD_ERROR_HANDLE);

    PROCESS_INFORMATION process;
    ZeroMemory(&process, sizeof(process));

    string commandLine = "\"" + getChildPath() + "\" " + to_string(GetCurrentProcessId());
    char command[MAX_PATH + 50];
    strcpy_s(command, commandLine.c_str());

    logMessage("Parent: calling CreateProcessA(BonusCalculator.exe)");
    BOOL created = CreateProcessA(NULL, command, NULL, NULL, TRUE, 0, NULL, NULL, &startup, &process);
    if (!created)
    {
        logMessage("Parent: CreateProcessA failed, error " + to_string(GetLastError()));
        CloseHandle(childInRead);
        CloseHandle(childInWrite);
        CloseHandle(childOutRead);
        CloseHandle(childOutWrite);
        return "";
    }
    logMessage("Parent PID = " + to_string(GetCurrentProcessId())
             + ", Child PID = " + to_string(process.dwProcessId));

    CloseHandle(childInRead);
    CloseHandle(childOutWrite);

    DWORD written;
    WriteFile(childInWrite, inputData.c_str(), (DWORD)inputData.length(), &written, NULL);
    CloseHandle(childInWrite);
    logMessage("Parent: sent " + to_string(written) + " bytes to the child through pipe 1");

    string result = "";
    char buffer[1024];
    DWORD bytesRead;
    while (ReadFile(childOutRead, buffer, sizeof(buffer), &bytesRead, NULL) && bytesRead > 0)
    {
        result.append(buffer, bytesRead);
    }
    CloseHandle(childOutRead);
    logMessage("Parent: received " + to_string(result.length()) + " bytes from the child through pipe 2");

    logMessage("Parent: waiting for the child to finish (WaitForSingleObject)");
    WaitForSingleObject(process.hProcess, INFINITE);
    DWORD exitCode;
    GetExitCodeProcess(process.hProcess, &exitCode);
    logMessage("Parent: child finished with exit code " + to_string(exitCode));

    CloseHandle(process.hProcess);
    CloseHandle(process.hThread);
    return result;
}

const int MAX_DEMO_STUDENTS = 10;

HANDLE recordsMutex;
int demoSession;
string demoIds[MAX_DEMO_STUDENTS];
int demoIdCount = 0;
int presentCount = 0;
int absentCount = 0;
bool receiverFinished = false;

void lockRecords(string threadName)
{
    logMessage(threadName + ": waiting for the lock...");
    WaitForSingleObject(recordsMutex, INFINITE);
    logMessage(threadName + ": lock acquired");
}

void unlockRecords(string threadName)
{
    ReleaseMutex(recordsMutex);
    logMessage(threadName + ": lock released");
}

DWORD WINAPI receiverThread(LPVOID)
{
    logMessage("Receiver thread started (job: receive attendance registrations)");
    for (int i = 0; i < demoIdCount; i++)
    {
        Sleep(300);

        lockRecords("Receiver");
        if (findRecord(demoSession, demoIds[i]) == -1)
        {
            addRecord(demoSession, demoIds[i]);
            presentCount++;
            absentCount--;
        }
        unlockRecords("Receiver");

        logMessage("Receiver: student " + demoIds[i] + " registered");
    }

    lockRecords("Receiver");
    receiverFinished = true;
    unlockRecords("Receiver");

    logMessage("Receiver thread finished");
    return 0;
}

DWORD WINAPI saverThread(LPVOID)
{
    logMessage("Saver thread started (job: save records in the background)");
    bool finished = false;
    while (!finished)
    {
        Sleep(500);

        lockRecords("Saver");
        saveRecords();
        int present = presentCount;
        int absent = absentCount;
        finished = receiverFinished;
        unlockRecords("Saver");

        logMessage("Saver: records.txt saved. Present = " + to_string(present)
                 + ", Absent = " + to_string(absent));
    }
    logMessage("Saver thread finished");
    return 0;
}

void runAttendanceThreads(int sessionIndex, string ids[], int count, int present, int absent)
{
    demoSession = sessionIndex;
    demoIdCount = count;
    for (int i = 0; i < count; i++)
    {
        demoIds[i] = ids[i];
    }
    presentCount = present;
    absentCount = absent;
    receiverFinished = false;

    recordsMutex = CreateMutexA(NULL, FALSE, NULL);
    logMessage("Main thread: mutex created, starting 2 threads");

    DWORD receiverId, saverId;
    HANDLE threads[2];
    threads[0] = CreateThread(NULL, 0, receiverThread, NULL, 0, &receiverId);
    threads[1] = CreateThread(NULL, 0, saverThread, NULL, 0, &saverId);
    logMessage("Main thread: Receiver TID = " + to_string(receiverId)
             + ", Saver TID = " + to_string(saverId));

    WaitForMultipleObjects(2, threads, TRUE, INFINITE);
    logMessage("Main thread: both threads finished");

    CloseHandle(threads[0]);
    CloseHandle(threads[1]);
    CloseHandle(recordsMutex);
}

const int RACE_THREADS = 4;
const int RACE_LOOPS = 100000;

volatile int attendanceCounter = 0;
bool raceUseMutex = false;
HANDLE counterMutex;

DWORD WINAPI gateThread(LPVOID)
{
    logMessage("Gate thread started");
    for (int i = 0; i < RACE_LOOPS; i++)
    {
        if (raceUseMutex) WaitForSingleObject(counterMutex, INFINITE);

        int temp = attendanceCounter;
        temp = temp + 1;
        attendanceCounter = temp;

        if (raceUseMutex) ReleaseMutex(counterMutex);
    }
    logMessage("Gate thread finished");
    return 0;
}

void runRaceTest(bool withMutex)
{
    attendanceCounter = 0;
    raceUseMutex = withMutex;
    counterMutex = CreateMutexA(NULL, FALSE, NULL);

    if (withMutex) logMessage("===== Race test WITH mutex =====");
    else logMessage("===== Race test WITHOUT mutex =====");

    HANDLE threads[RACE_THREADS];
    for (int i = 0; i < RACE_THREADS; i++)
    {
        threads[i] = CreateThread(NULL, 0, gateThread, NULL, 0, NULL);
    }
    WaitForMultipleObjects(RACE_THREADS, threads, TRUE, INFINITE);
    for (int i = 0; i < RACE_THREADS; i++)
    {
        CloseHandle(threads[i]);
    }
    CloseHandle(counterMutex);

    int expected = RACE_THREADS * RACE_LOOPS;
    logMessage("Expected = " + to_string(expected) + ", Result = " + to_string(attendanceCounter));
    if (attendanceCounter == expected)
    {
        logMessage("CORRECT: no registration was lost");
    }
    else
    {
        logMessage("RACE CONDITION: " + to_string(expected - attendanceCounter) + " registrations were lost!");
    }
}

#endif
