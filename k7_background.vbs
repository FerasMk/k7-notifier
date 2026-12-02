' K7 NOTIFIER launcher: runs the program hidden (no black window).
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")
here = fso.GetParentFolderName(WScript.ScriptFullName)
sh.CurrentDirectory = here
nodeExe = "node"
If fso.FileExists(here & "\runtime\node.exe") Then
  nodeExe = """" & here & "\runtime\node.exe"""
ElseIf fso.FileExists("C:\Program Files\nodejs\node.exe") Then
  nodeExe = """C:\Program Files\nodejs\node.exe"""
End If
sh.Run "cmd /c """ & nodeExe & " k7_notifier.js --background > k7.log 2>&1""", 0, False
