# ------------------------------------------------------------
# Makes the Visual Studio project gui\CAP_GUI.vcxproj from gui\CAP_GUI.pro
# Run it again after adding files to the GUI, then click "Reload" in Visual Studio.
# ------------------------------------------------------------
$root   = Split-Path -Parent $PSScriptRoot
$vcvars = "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
$qtBin  = "C:\Qt\6.12.0\msvc2022_64\bin"

# 1) The list of QML files inside gui\gui.qrc
$files = Get-ChildItem "$root\gui\qml" -File | Sort-Object Name | ForEach-Object { "        <file>qml/$($_.Name)</file>" }
$qrc = @("<RCC>", "    <qresource prefix=""/"">", "        <file>logo.svg</file>", "        <file>logo_mark.svg</file>") + $files + @("    </qresource>", "</RCC>")
[IO.File]::WriteAllLines("$root\gui\gui.qrc", $qrc, (New-Object Text.UTF8Encoding($false)))

# 2) qmake writes CAP_GUI.vcxproj
Push-Location "$root\gui"
cmd /c "`"$vcvars`" >nul 2>nul && `"$qtBin\qmake.exe`" -tp vc CAP_GUI.pro"
$code = $LASTEXITCODE
Pop-Location
if ($code -ne 0) { Write-Host "qmake failed"; exit 1 }

# 3) Visual Studio runs the program in the main folder (same data files as the console)
#    and finds the Qt DLLs in the Qt folder
$file = "$root\gui\CAP_GUI.vcxproj"
$text = [IO.File]::ReadAllText($file)
$debugSettings = @"
  <PropertyGroup>
    <LocalDebuggerWorkingDirectory>`$(SolutionDir)</LocalDebuggerWorkingDirectory>
    <LocalDebuggerEnvironment>PATH=$qtBin;%PATH%</LocalDebuggerEnvironment>
    <DebuggerFlavor>WindowsLocalDebugger</DebuggerFlavor>
  </PropertyGroup>
"@
$marker = '<Import Project="$(VCTargetsPath)\Microsoft.Cpp.targets" />'
$text = $text.Replace($marker, $debugSettings + "  " + $marker)
[IO.File]::WriteAllText($file, $text, (New-Object Text.UTF8Encoding($false)))
Write-Host "Visual Studio project updated: $file"
