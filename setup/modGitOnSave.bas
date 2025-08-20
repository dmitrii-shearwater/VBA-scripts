Attribute VB_Name = "modGitOnSave"
Option Explicit

' ==== CONFIG ====
Private Const SRC_DIR As String = "src"
Private Const GIT_EXE As String = "git" 
Private Const REMOTE_NAME As String = "origin"
Private Const BRANCH_NAME As String = "main"
Private Const AUTO_PUSH As Boolean = True
Private Const COMMIT_EMPTY As Boolean = False

Private Const ctStdModule As Long = 1
Private Const ctClassModule As Long = 2
Private Const ctMSForm As Long = 3
Private Const ctDocument As Long = 100

Public Sub GitExportCommitPush(Optional ByVal customMessage As String)
    EnsureSrcFolder
    ExportAllModules

    Dim msg As String
    If Len(customMessage) > 0 Then
        msg = customMessage
    Else
        msg = "Auto-save: " & ThisWorkbook.Name & " @ " & Format(Now, "yyyy-mm-dd HH:nn:ss")
    End If

    Call GitRun("add -A")

    Dim rc As Long
    If COMMIT_EMPTY Then
        rc = GitRun("commit -m " & QQ(msg) & " --allow-empty")
    Else
        Dim diffRc As Long
        diffRc = GitRun("diff --cached --quiet")
        If diffRc = 1 Then
            rc = GitRun("commit -m " & QQ(msg))
        End If
    End If

    If AUTO_PUSH Then
        Call GitRun("push " & REMOTE_NAME & " " & BRANCH_NAME)
    End If
End Sub

Private Sub ExportAllModules()
    Dim vbproj As Object, vbcomp As Object
    Set vbproj = ThisWorkbook.VBProject
    EnsureSrcFolder

    For Each vbcomp In vbproj.VBComponents
        Dim target As String
        Select Case vbcomp.Type
            Case ctStdModule:  target = SrcPath() & vbcomp.Name & ".bas"
            Case ctClassModule: target = SrcPath() & vbcomp.Name & ".cls"
            Case ctMSForm:     target = SrcPath() & vbcomp.Name & ".frm"
            Case ctDocument:   target = SrcPath() & vbcomp.Name & ".cls"
            Case Else:         target = ""
        End Select
        If Len(target) > 0 Then vbcomp.Export target
    Next vbcomp
End Sub

Private Sub EnsureSrcFolder()
    Dim fso As Object
    Set fso = CreateObject("Scripting.FileSystemObject")
    If Not fso.FolderExists(SrcPath()) Then fso.CreateFolder SrcPath()
End Sub

Private Function SrcPath() As String
    SrcPath = RepoRoot() & "\\" & SRC_DIR & "\\"
End Function

Private Function RepoRoot() As String
    Dim fso As Object, p As String, i As Long
    Set fso = CreateObject("Scripting.FileSystemObject")
    p = ThisWorkbook.Path
    For i = 1 To 6
        If fso.FolderExists(p & "\\.git") Then
            RepoRoot = p
            Exit Function
        End If
        If Not fso.FolderExists(p) Then Exit For
        On Error Resume Next
        p = fso.GetParentFolderName(p)
        On Error GoTo 0
        If Len(p) = 0 Then Exit For
    Next
    RepoRoot = ThisWorkbook.Path
End Function

Private Function GitRun(ByVal args As String) As Long
    Dim sh As Object, cmd As String
    Set sh = CreateObject("WScript.Shell")
    cmd = "cmd.exe /c cd /d " & QQ(RepoRoot()) & " && " & QQ(GIT_EXE) & " " & args
    GitRun = sh.Run(cmd, 0, True)
End Function

Private Function QQ(ByVal s As String) As String
    QQ = """" & s & """"
End Function

