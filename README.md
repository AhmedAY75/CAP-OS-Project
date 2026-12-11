# CAP - Class Attendance & Participation (Operating Systems Project)

A Windows attendance program for the university. A doctor or a TA starts an attendance session
and gets a random 4-digit code (and a QR code). Students type the code to be marked present.
The program keeps every student's attendance, warns students after 4 absences, gives bonus points,
handles excused absences and exports the course report to Excel.

For the **Operating Systems** course, CAP shows six OS features (Windows API, `<windows.h>`):

| # | Feature | Where | Chapter |
|---|---|---|---|
| 1 | Process creation: the parent starts a child with `CreateProcessA`, prints both PIDs and waits for it | `os/os_features.h` - `runBonusCalculator` | Ch 3 |
| 2 | Inter-process communication with two anonymous pipes | `os/os_features.h`, `bonus/BonusCalculator.cpp` | Ch 3 |
| 3 | Two threads with clear jobs (Receiver and Saver) | `os/os_features.h` - `runAttendanceThreads` | Ch 4 |
| 4 | A mutex that protects the attendance records and the absence counters | `os/os_features.h` - `recordsMutex` | Ch 6 |
| 5 | Race condition test without and with a mutex | `os/os_features.h` - `runRaceTest` | Ch 6 |
| 6 | A log with PIDs, Thread IDs and lock acquired / released | `logMessage` (console and GUI Log panel) | Ch 3, 4, 6 |

The full report is in [`Report/CAP_OS_Report.pdf`](Report/CAP_OS_Report.pdf).

## Demo videos and ready-to-run programs

On the [**Releases**](https://github.com/AhmedAY75/CAP-OS-Project/releases) page:

| File | Content |
|---|---|
| `CAP_OS_Demo.mp4` | Demo of the GUI version and its OS Demo page (1:31) |
| `CAP_OS_Console_Demo.mp4` | Demo of the console version and its OS Demo menu (1:16) |
| `CAP_OS_Ready_To_Run.zip` | The programs already built: unzip and double-click `CAP_GUI.exe` or `CAP_Console.exe` (no Visual Studio or Qt needed) |

## Team

| Name | ID |
|---|---|
| Ahmed Ayman | 122500018 |
| Omar Ali | 122500008 |
| Hossam Ahmed | 122500009 |
| Ebraam Robert | 192300002 |
| David Fady | 192400020 |
| Yassin Mohamed | 192400008 |
| Yassin Ramy | 192400016 |
| Arwa Ahmed | 192400766 |

Supervisors: Dr. Fatma Sakr, Eng. Rahma Ali, Eng. Reham Mohamed

## Folders

| Path | Content |
|---|---|
| `CAP.sln` | Visual Studio solution (3 programs) |
| `core/cap.h` | The classes and the data (shared by the console and the GUI) |
| `console/console.cpp` | The console program |
| `gui/` | The GUI program (Qt 6 / QML) |
| `os/os_features.h` | The OS features: processes, pipes, threads, mutexes, race test, log |
| `bonus/BonusCalculator.cpp` | The child program that CAP starts |
| `Report/` | The project report (PDF and Word) |

## Build and run

- Visual Studio 2022 with **Desktop development with C++**.
- For the GUI only: Qt 6.12.0 (MSVC 2022 64-bit) in `C:\Qt\6.12.0\msvc2022_64`.
- Open `CAP.sln`, set **CAP_Console** or **CAP_GUI** as the startup project and press **F5**.

## Try the OS demo

1. Log in as the doctor `Fatma` / `1234`.
2. Start an attendance for `SET213`.
3. Console: choose **10. OS Demo**. GUI: press **OS Demo** in the top bar.

Accounts: admin `admin` / `admin`, doctor `Fatma` / `1234`, TA `Rahma` / `1234`,
student `122500002` / `122500002` (must change the password on the first login).
