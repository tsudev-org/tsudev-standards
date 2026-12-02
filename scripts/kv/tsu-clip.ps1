# tsu-clip.ps1 - trợ giúp clipboard Windows cho tsu-nhan-bi-mat (WSL). KHÔNG in bí mật ra ngoài trừ lệnh `get` (stdout cho script gọi).
#   get            : in văn bản hiện có trong clipboard (không xuống dòng thêm)
#   purge <h1,h2>  : xoá clipboard hiện tại nếu trùng mã băm SHA-256; xoá các mục trùng mã băm khỏi lịch sử Win+V
#   selftest       : kiểm môi trường (STA, Windows.Forms, WinRT clipboard history) - không đọc nội dung
# Dùng .NET + WinRT trực tiếp, không phụ thuộc cmdlet Microsoft.PowerShell.Utility (DISK_AND_WSL_SAFETY.md D3).
param([string]$Cmd = 'get', [string]$Arg = '')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms

function Get-Sha([string]$s) {
  $sha = [System.Security.Cryptography.SHA256]::Create()
  $b = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($s))
  return (-join ($b | ForEach-Object { $_.ToString('x2') }))
}

function Get-Text {
  if ([System.Windows.Forms.Clipboard]::ContainsText()) { return [System.Windows.Forms.Clipboard]::GetText() }
  return ''
}

$script:AsTask = $null
function Wait-Op($op, [Type]$t) {
  if (-not $script:AsTask) {
    Add-Type -AssemblyName System.Runtime.WindowsRuntime
    $script:AsTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' })[0]
  }
  $task = $script:AsTask.MakeGenericMethod($t).Invoke($null, @($op))
  [void]$task.Wait(15000)
  return $task.Result
}

switch ($Cmd) {
  'get' {
    $t = Get-Text
    if ($t) { [Console]::Out.Write($t) }
  }
  'purge' {
    $want = @($Arg.Split(',') | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
    $cur = Get-Text
    $cleared = $false
    if ($cur -and ($want -contains (Get-Sha $cur.Trim()))) { [System.Windows.Forms.Clipboard]::Clear(); $cleared = $true }
    $del = 0
    try {
      [void][Windows.ApplicationModel.DataTransfer.Clipboard, Windows.ApplicationModel.DataTransfer, ContentType = WindowsRuntime]
      $res = Wait-Op ([Windows.ApplicationModel.DataTransfer.Clipboard]::GetHistoryItemsAsync()) ([Windows.ApplicationModel.DataTransfer.ClipboardHistoryItemsResult])
      if ($res -and $res.Items) {
        foreach ($it in @($res.Items)) {
          try {
            $txt = Wait-Op ($it.Content.GetTextAsync()) ([string])
            if ($txt -and ($want -contains (Get-Sha $txt.Trim()))) {
              if ([Windows.ApplicationModel.DataTransfer.Clipboard]::DeleteItemFromHistory($it)) { $del++ }
            }
          } catch { }
        }
      }
      [Console]::Out.Write("da xoa clipboard hien tai: $cleared; xoa $del muc khoi lich su Win+V")
    } catch {
      [Console]::Out.Write("da xoa clipboard hien tai: $cleared; lich su Win+V: khong truy cap duoc ($($_.Exception.GetType().Name))")
    }
  }
  'selftest' {
    $sta = [System.Threading.Thread]::CurrentThread.GetApartmentState()
    $hist = 'khong ro'
    try {
      [void][Windows.ApplicationModel.DataTransfer.Clipboard, Windows.ApplicationModel.DataTransfer, ContentType = WindowsRuntime]
      $hist = [Windows.ApplicationModel.DataTransfer.Clipboard]::IsHistoryEnabled()
    } catch { $hist = "loi $($_.Exception.GetType().Name)" }
    [Console]::Out.Write("apartment=$sta; co-van-ban=$([System.Windows.Forms.Clipboard]::ContainsText()); lich-su-WinV=$hist")
  }
  default { [Console]::Error.Write("lenh la: $Cmd"); exit 2 }
}
