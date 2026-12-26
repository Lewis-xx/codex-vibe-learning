Option Explicit
Dim sh, fs, root, node, code, args
Set sh = CreateObject("WScript.Shell")
Set fs = CreateObject("Scripting.FileSystemObject")
root = fs.GetParentFolderName(WScript.ScriptFullName)
sh.CurrentDirectory = root
node = sh.ExpandEnvironmentStrings("%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\node\bin\node.exe")
If Not fs.FileExists(node) Then node = "node.exe"
args = """" & node & """ """ & root & "\serve.mjs"""
If WScript.Arguments.Count > 0 Then
  If WScript.Arguments(0) = "stop" Then args = args & " stop"
End If
code = sh.Run(args, 0, True)
If code <> 0 Then MsgBox "Vibe Learning (Codex) could not start. Check port 4179 and learning-data\server.log.", 48, "Vibe Learning (Codex)"
WScript.Quit code
