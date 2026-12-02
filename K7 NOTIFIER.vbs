' K7 NOTIFIER launcher: if the program is already running it just opens the dashboard again,
' otherwise it starts the program hidden (no black window).
Set fso = CreateObject("Scripting.FileSystemObject")
Set sh = CreateObject("WScript.Shell")
here = fso.GetParentFolderName(WScript.ScriptFullName)
sh.CurrentDirectory = here
On Error Resume Next
Set http = CreateObject("WinHttp.WinHttpRequest.5.1")
http.SetTimeouts 1000, 1000, 2000, 2000
http.Open "POST", "http://127.0.0.1:7777/api/open-dashboard", False
http.SetRequestHeader "X-K7", "1"
http.SetRequestHeader "Content-Type", "application/json"
http.Send "{}"
If Err.Number = 0 Then
  If http.Status = 200 Then WScript.Quit 0
End If
Err.Clear
On Error GoTo 0
nodeExe = "node"
If fso.FileExists(here & "\runtime\node.exe") Then
  nodeExe = """" & here & "\runtime\node.exe"""
ElseIf fso.FileExists("C:\Program Files\nodejs\node.exe") Then
  nodeExe = """C:\Program Files\nodejs\node.exe"""
End If
sh.Run "cmd /c """ & nodeExe & " k7_notifier.js > k7.log 2>&1""", 0, False
