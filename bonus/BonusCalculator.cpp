#include <windows.h>
#include <iostream>
#include <string>
using namespace std;

const int MAX_STUDENTS = 1000;

void logMessage(string text)
{
    cerr << "[PID " << GetCurrentProcessId() << " | TID " << GetCurrentThreadId()
         << "] Child: " << text << endl;
}

int calculateBonus(int attended, int total)
{
    if (total == 0)
    {
        return 0;
    }
    return attended * 5 / total;
}

int main(int argc, char* argv[])
{
    string parentPid = "?";
    if (argc > 1)
    {
        parentPid = argv[1];
    }
    logMessage("started. My PID = " + to_string(GetCurrentProcessId()) + ", Parent PID = " + parentPid);

    int count = 0;
    cin >> count;
    if (count > MAX_STUDENTS)
    {
        count = MAX_STUDENTS;
    }

    string ids[MAX_STUDENTS];
    int bonuses[MAX_STUDENTS];
    for (int i = 0; i < count; i++)
    {
        int attended, total;
        cin >> ids[i] >> attended >> total;
        bonuses[i] = calculateBonus(attended, total);
    }
    logMessage("read " + to_string(count) + " students from pipe 1");

    for (int i = 0; i < count; i++)
    {
        cout << ids[i] << " " << bonuses[i] << endl;
    }
    logMessage("sent the bonuses through pipe 2. Exiting.");

    return 0;
}
