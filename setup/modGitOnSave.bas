Attribute VB_Name = "modGitOnSave"
Option Explicit

Public Sub VBAExport(Optional ByVal customMessage As String)
    Dim exp As Long
    exp = ExportAllModules()
    If exp <> 0 Then
        MsgBox "Export failed. Exit code: " & exp, vbCritical
    End If
End Sub

Private Function ExportAllModules() As Long
    Dim sh As Object
    Dim cmd As String
    Dim workDir As String
    Dim parentDir As String



    workDir = ThisWorkbook.Path
    If Len(workDir) = 0 Then workDir = CurDir$

    parentDir = Left(workDir, InStrRev(workDir, "\") - 1)

    If Dir$(parentDir & "\vbac.wsf") = "" Then
        MsgBox "vbac.wsf not found in: " & parentDir, vbCritical
        ExportAllModules = -1
        Exit Function
    End If

    Set sh = CreateObject("WScript.Shell")
    sh.CurrentDirectory = parentDir

    cmd = "cscript //nologo vbac.wsf decombine"
    ExportAllModules = sh.Run(cmd, 0, True)
End Function
