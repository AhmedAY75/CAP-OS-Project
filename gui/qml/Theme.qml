pragma Singleton
import QtQuick
import QtCore

// Colors, fonts, language and icons of the whole app
QtObject {
    id: theme

    // ----- Saved choices (dark mode and language) -----
    property Settings store: Settings {
        category: "CAP"
        property bool dark: false
        property bool arabic: false
    }
    readonly property bool dark: store.dark
    readonly property bool arabic: store.arabic
    function toggleDark() { store.dark = !store.dark }
    function toggleLanguage() { store.arabic = !store.arabic }

    // Any page can show a message at the top of the window
    signal toast(string message, bool ok)

    // ----- Logo colors (kept as they are) -----
    readonly property color red: "#B0121B"
    readonly property color redHover: "#C41D27"
    readonly property color gray: "#6E6E6E"

    // ----- Light / dark colors -----
    readonly property color bg:        dark ? "#111214" : "#F3F4F6"
    readonly property color surface:   dark ? "#1B1C20" : "#FFFFFF"
    readonly property color surface2:  dark ? "#24262B" : "#F6F7F8"
    readonly property color border:    dark ? "#2E3036" : "#E5E6E9"
    readonly property color text:      dark ? "#F1F1F3" : "#1D1E21"
    readonly property color sub:       dark ? "#A4A7AE" : "#6E6E6E"
    readonly property color muted:     dark ? "#71757D" : "#9B9DA2"
    readonly property color redSoft:   dark ? "#3A1619" : "#FBEBEC"
    readonly property color redText:   dark ? "#FF8A8F" : "#B0121B"
    readonly property color green:     dark ? "#3FCB86" : "#178A55"
    readonly property color greenSoft: dark ? "#14301F" : "#E6F5ED"
    readonly property color gold:      dark ? "#F2C14E" : "#B07800"
    readonly property color goldSoft:  dark ? "#33290F" : "#FFF3D1"
    readonly property color shadow:    dark ? "#000000" : "#1D1E21"
    readonly property real shadowOpacity: dark ? 0.55 : 0.10

    readonly property string font: "Segoe UI"

    // ----- Arabic translation. Every text in the app passes through t() -----
    function t(text) {
        if (!arabic) return text
        var arabicText = words[text]
        return arabicText === undefined ? text : arabicText
    }

    readonly property var words: ({
        "Welcome back": "أهلاً بيك",
        "Sign in with your university ID": "سجّل الدخول بالرقم الجامعي",
        "University ID or username": "الرقم الجامعي أو اسم المستخدم",
        "Password": "كلمة المرور",
        "Sign in": "تسجيل الدخول",
        "Students: your first password is your ID.": "الطلاب: أول كلمة مرور هي الرقم الجامعي.",
        "Wrong username or password.": "اسم المستخدم أو كلمة المرور غلط.",
        "Choose a new password": "اختار كلمة مرور جديدة",
        "This is your first login. Change the password that is your ID.": "دي أول مرة تدخل. غيّر كلمة المرور اللي هي رقمك الجامعي.",
        "New password": "كلمة المرور الجديدة",
        "Confirm new password": "تأكيد كلمة المرور الجديدة",
        "Old password": "كلمة المرور القديمة",
        "At least 4 characters": "4 حروف على الأقل",
        "Not your ID": "مش الرقم الجامعي",
        "The two passwords match": "كلمتين المرور زي بعض",
        "Save and continue": "حفظ ومتابعة",
        "Back to sign in": "رجوع لتسجيل الدخول",
        "The two passwords are not the same.": "كلمتين المرور مش زي بعض.",
        "Password must be at least 4 characters (and not your ID).": "كلمة المرور لازم تكون 4 حروف على الأقل (ومش الرقم الجامعي).",
        "Wrong password.": "كلمة المرور غلط.",
        "Password changed": "اتغيرت كلمة المرور",
        "Change password": "تغيير كلمة المرور",
        "Keep your account safe": "خلي حسابك في أمان",
        "Save": "حفظ",
        "Logout": "تسجيل الخروج",
        "Light mode": "الوضع الفاتح",
        "Dark mode": "الوضع الداكن",
        "Good morning": "صباح الخير",
        "Good afternoon": "مساء الخير",
        "Good evening": "مساء الخير",
        "Student": "طالب",
        "Doctor": "دكتور",
        "TA": "معيد",
        "Admin": "مسؤول النظام",
        "Courses": "المواد",
        "Times attended": "مرات الحضور",
        "Attendance rate": "نسبة الحضور",
        "Lectures given": "المحاضرات اللي اتعملت",
        "Sections given": "السكاشن اللي اتعملت",
        "Present now": "حاضرين دلوقتي",
        "Students": "الطلاب",
        "Lectures and sections": "المحاضرات والسكاشن",
        "Enter attendance code": "إدخال كود الحضور",
        "Type the code on the screen": "اكتب الكود اللي على الشاشة",
        "My attendance": "حضوري",
        "Lectures and sections, course by course": "المحاضرات والسكاشن لكل مادة",
        "My profile": "بياناتي",
        "Your university data": "بياناتك في الجامعة",
        "Attendance": "الحضور",
        "Start, follow and close the attendance": "ابدأ الحضور وتابعه واقفله",
        "Course report": "تقرير المادة",
        "Who attended and how many times": "مين حضر وكام مرة",
        "Attendance grades": "درجات الحضور",
        "Change a student's grade": "عدّل درجة طالب",
        "My courses": "موادي",
        "Your courses and times": "موادك ومواعيدها",
        "Add and delete courses and times": "إضافة وحذف المواد ومواعيدها",
        "Doctors and TAs attendance": "حضور الدكاترة والمعيدين",
        "Lectures and sections given": "المحاضرات والسكاشن اللي اتعملت",
        "All the students of the university": "كل طلاب الجامعة",
        "Attendance is open": "الحضور مفتوح",
        "Open": "فتح",
        "Enter the attendance code": "اكتب كود الحضور",
        "Look at the doctor's screen and type the 4 numbers.": "بص على شاشة الدكتور واكتب الـ 4 أرقام.",
        "Confirm attendance": "تأكيد الحضور",
        "You're present": "اتسجلت حاضر",
        "Done": "تمام",
        "Wrong code, or the attendance is closed.": "الكود غلط، أو الحضور اتقفل.",
        "You are already present.": "إنت متسجل حاضر بالفعل.",        "Lecture": "محاضرة",
        "Section": "سكشن",
        "Lectures": "المحاضرات",
        "Sections": "السكاشن",
        "Present": "حاضر",
        "Absent": "غايب",
        "grade": "درجة",
        "of": "من",
        "No lectures yet": "لسه مفيش محاضرات",
        "No sections yet": "لسه مفيش سكاشن",
        "You have no courses.": "مفيش مواد ليك.",
        "ID": "الرقم الجامعي",
        "Name": "الاسم",
        "College": "الكلية",
        "Major": "التخصص",
        "Level": "المستوى",
        "Lecture group": "جروب المحاضرة",
        "Section group": "جروب السكشن",
        "Choose a course to start a new": "اختار مادة عشان تبدأ",
        "Start": "ابدأ",
        "Next": "الجاية",
        "Attendance code": "كود الحضور",
        "Close attendance": "قفل الحضور",
        "Close the attendance?": "تقفل الحضور؟",
        "Students can't enter the code after you close it.": "الطلاب مش هيقدروا يدخلوا الكود بعد ما تقفله.",
        "Cancel": "إلغاء",
        "Attendance closed": "الحضور اتقفل",
        "Student ID": "الرقم الجامعي للطالب",
        "Student added": "الطالب اتضاف",
        "Student removed": "الطالب اتشال",
        "No one is present yet.": "لسه محدش حضر.",
        "There is no student with this ID.": "مفيش طالب بالرقم ده.",
        "This student is already present.": "الطالب ده متسجل حاضر بالفعل.",
        "This student is not in the attendance.": "الطالب ده مش في الحضور.",
        "Close the open attendance first.": "اقفل الحضور المفتوح الأول.",
        "You do not teach this course.": "إنت مش بتدرّس المادة دي.",
        "Course": "المادة",
        "Search by name or ID": "دوّر بالاسم أو الرقم الجامعي",
        "Average attendance": "متوسط الحضور",
        "Present in every lecture": "الحضور في كل محاضرة",
        "Present in every section": "الحضور في كل سكشن",
        "Group": "الجروب",
        "Attended": "حضر",
        "No students in this level.": "مفيش طلاب في المستوى ده.",
        "No one attended this": "محدش حضر",
        "No sessions yet for this course.": "لسه مفيش جلسات للمادة دي.",
        "The grade must be from 0 to 5.": "الدرجة لازم تكون من 0 لـ 5.",
        "Add course": "إضافة مادة",
        "New course": "مادة جديدة",
        "Course code": "كود المادة",
        "Course name": "اسم المادة",
        "Lecture day and time": "ميعاد المحاضرة",
        "Section day and time": "ميعاد السكشن",
        "Course added": "المادة اتضافت",
        "Course deleted": "المادة اتمسحت",
        "Delete": "حذف",
        "Delete this course?": "تمسح المادة دي؟",
        "Its lectures and sections stay saved.": "المحاضرات والسكاشن بتاعتها هتفضل محفوظة.",
        "This course code already exists.": "كود المادة ده موجود بالفعل.",
        "Course code must be one word.": "كود المادة لازم يكون كلمة واحدة.",
        "Write the course name.": "اكتب اسم المادة.",
        "Write the lecture and section times.": "اكتب ميعاد المحاضرة والسكشن.",
        "There is no doctor with this username.": "مفيش دكتور بالاسم ده.",
        "There is no TA with this username.": "مفيش معيد بالاسم ده.",
        "No courses yet.": "لسه مفيش مواد.",
        "students": "طالب",
        "Bonus": "البونص",
        "Bonus, excused absence, add or remove students": "البونص، والغياب بعذر، وإضافة أو شيل طلاب",
        "Add a student: name or ID": "ضيف طالب: الاسم أو الرقم",
        "Excused": "بعذر",
        "Absent with an excuse (counts as present)": "غايب بعذر (بيتحسب حاضر)",
        "Remove from this lecture": "شيله من المحاضرة دي",
        "This session was not found.": "المحاضرة دي مش موجودة.",
        "This student does not take this course.": "الطالب ده مش بياخد المادة دي.",
        "An excused student can't get a bonus.": "الطالب الغايب بعذر مياخدش بونص.",
        "Only a student added after closing can be excused.": "العذر بس للطالب اللي اتضاف بعد قفل المحاضرة.",
        "Export to Excel": "تصدير لإكسل",
        "Saved to Excel file": "اتحفظ في ملف إكسل",
        "The file could not be saved.": "الملف ماتحفظش.",
        "Warning": "إنذار",
        "You missed": "إنت غبت",
        "lectures in": "محاضرات في",
        "sections in": "سكاشن في",
        "absences": "مرات غياب",
        "Show": "عرض",
        "Give bonus": "إضافة بونص",
        "Remove bonus": "شيل بونص",
        "The bonus must be from 0 to 5.": "البونص لازم يكون من 0 لـ 5.",
        "No students found.": "مفيش طلاب بالبحث ده.",
        "OS Demo": "ديمو نظم التشغيل",
        "Processes, threads, mutex and the log": "العمليات والـ threads والـ mutex واللوج",
        "Bonus calculator": "حساب البونص",
        "Child process + pipes": "عملية ابن + pipes",
        "Attendance threads": "threads الحضور",
        "2 threads + mutex (open attendance)": "2 threads + mutex (الحضور المفتوح)",
        "Race condition test": "اختبار الـ race condition",
        "Without / with mutex": "من غير / مع الـ mutex",
        "Run": "تشغيل",
        "Log": "اللوج",
        "Clear": "مسح",
        "Start an attendance first.": "ابدأ الحضور الأول.",
        "Wait for the running demo to finish.": "استنى الديمو اللي شغال يخلص."
    })

    // ----- Icons: simple outline drawings (24 x 24) -----
    readonly property var icons: ({
        "qr": "M4 4h6v6H4z M14 4h6v6h-6z M4 14h6v6H4z M14 14h2v2h-2z M18 14h2 M14 18h2 M18 18h2v2 M18 16v.01",
        "chart": "M4 20h16 M7 16v-5 M12 16V7 M17 16v-8",
        "user": "M12 12a4 4 0 1 0 0-8a4 4 0 0 0 0 8z M5 20c0-3.6 3.1-6 7-6s7 2.4 7 6",
        "users": "M9 11a3.5 3.5 0 1 0 0-7a3.5 3.5 0 0 0 0 7z M3 20c0-3.1 2.7-5 6-5s6 1.9 6 5 M16 4.3a3.5 3.5 0 0 1 0 6.4 M17.5 15.2c2.2.5 3.5 2.2 3.5 4.8",
        "lock": "M6 11h12v9H6z M8 11V8a4 4 0 0 1 8 0v3 M12 15v2",
        "book": "M5 4h11a3 3 0 0 1 3 3v13H8a3 3 0 0 1-3-3z M5 17a3 3 0 0 1 3-3h11",
        "edit": "M4 20h4L19 9l-4-4L4 16z M13.5 6.5l4 4",
        "logout": "M14 8V5a1 1 0 0 0-1-1H5a1 1 0 0 0-1 1v14a1 1 0 0 0 1 1h8a1 1 0 0 0 1-1v-3 M9 12h11 M17 9l3 3l-3 3",
        "sun": "M12 16a4 4 0 1 0 0-8a4 4 0 0 0 0 8z M12 2v2 M12 20v2 M4.9 4.9l1.4 1.4 M17.7 17.7l1.4 1.4 M2 12h2 M20 12h2 M4.9 19.1l1.4-1.4 M17.7 6.3l1.4-1.4",
        "moon": "M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5z",
        "globe": "M12 21a9 9 0 1 0 0-18a9 9 0 0 0 0 18z M3.6 9h16.8 M3.6 15h16.8 M12 3c2.4 2.5 3.5 5.5 3.5 9s-1.1 6.5-3.5 9 M12 3c-2.4 2.5-3.5 5.5-3.5 9s1.1 6.5 3.5 9",
        "check": "M5 12l5 5L20 7",
        "x": "M6 6l12 12 M18 6L6 18",
        "plus": "M12 5v14 M5 12h14",
        "minus": "M5 12h14",
        "trash": "M4 7h16 M10 11v6 M14 11v6 M5 7l1 12a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2l1-12 M9 7V4h6v3",
        "back": "M5 12h14 M5 12l6-6 M5 12l6 6",
        "arrow": "M5 12h14 M13 6l6 6l-6 6",
        "play": "M7 4v16l13-8z",
        "stop": "M6 6h12v12H6z",
        "clock": "M12 21a9 9 0 1 0 0-18a9 9 0 0 0 0 18z M12 7v5l3 3",
        "calendar": "M4 6h16v14H4z M4 10h16 M8 3v4 M16 3v4",
        "eye": "M2 12s4-7 10-7s10 7 10 7s-4 7-10 7S2 12 2 12z M12 15a3 3 0 1 0 0-6a3 3 0 0 0 0 6z",
        "search": "M10 17a7 7 0 1 0 0-14a7 7 0 0 0 0 14z M21 21l-6-6",
        "id": "M3 5h18v14H3z M7 15h4 M7 10a1.5 1.5 0 1 0 3 0a1.5 1.5 0 0 0-3 0 M14 9h4 M14 13h4",
        "school": "M2 9l10-5l10 5l-10 5z M6 11v5c0 1.7 2.7 3 6 3s6-1.3 6-3v-5 M22 9v6",
        "layers": "M12 4l8 4l-8 4l-8-4z M4 12l8 4l8-4 M4 16l8 4l8-4",
        "chevron": "M6 9l6 6l6-6",
        "alert": "M12 4l9 16H3z M12 10v4 M12 17v.01",
        "star":"M12 3.5l2.6 5.3l5.8.8l-4.2 4.1l1 5.8L12 16.8l-5.2 2.7l1-5.8l-4.2-4.1l5.8-.8z",
        "download": "M12 4v11 M7 10l5 5l5-5 M5 20h14"
    })
}
