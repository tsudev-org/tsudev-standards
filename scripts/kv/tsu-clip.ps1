# tsu-clip.ps1 - trợ giúp clipboard Windows cho tsu-nhan-bi-mat (WSL). KHÔNG in bí mật ra ngoài trừ lệnh `get` (stdout cho script gọi).
#   get            : in văn bản hiện có trong clipboard (không xuống dòng thêm)
#   purge <h1,h2>  : xoá clipboard hiện tại nếu trùng mã băm SHA-256; xoá các mục trùng mã băm khỏi lịch sử Win+V
#   selftest       : kiểm môi trường (STA, Windows.Forms, WinRT clipboard history) - không đọc nội dung
#   scan <unix>    : (05/12/2026) in các ỨNG VIÊN một dòng, không khoảng trắng, 8-4096 ký tự: dòng đầu `C<TAB>...` = clipboard hiện tại,
#                    sau đó `H<TAB>...` = mục văn bản lịch sử Win+V có thời điểm >= <unix>, mới nhất trước (stdout cho script gọi)
#   meta           : siêu dữ liệu clipboard (có văn bản?, độ dài, định dạng, số mục lịch sử) - KHÔNG in nội dung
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
  'scan' {
    $since = [DateTimeOffset]::FromUnixTimeSeconds([long]$(if ($Arg) { $Arg } else { '0' }))
    $ok = { param($x) $x -and ($x -notmatch '\s') -and $x.Length -ge 8 -and $x.Length -le 4096 }
    $out = New-Object System.Collections.Generic.List[string]
    $cur = (Get-Text).Trim()
    if (& $ok $cur) { $out.Add("C`t$cur") }
    try {
      [void][Windows.ApplicationModel.DataTransfer.Clipboard, Windows.ApplicationModel.DataTransfer, ContentType = WindowsRuntime]
      $res = Wait-Op ([Windows.ApplicationModel.DataTransfer.Clipboard]::GetHistoryItemsAsync()) ([Windows.ApplicationModel.DataTransfer.ClipboardHistoryItemsResult])
      if ($res -and $res.Items) {
        foreach ($it in (@($res.Items) | Sort-Object { $_.Timestamp } -Descending)) {
          if ($it.Timestamp -lt $since) { continue }
          try {
            if (-not $it.Content.Contains('Text')) { continue }
            $txt = (Wait-Op ($it.Content.GetTextAsync()) ([string])).Trim()
            if (& $ok $txt) { $out.Add("H`t$txt") }
          } catch { }
        }
      }
    } catch { }
    if ($out.Count) { [Console]::Out.Write(($out -join "`n")) }
  }
  'meta' {
    $t = Get-Text
    $fmt = @([System.Windows.Forms.Clipboard]::GetDataObject().GetFormats() | Select-Object -First 4) -join ','
    $n = 'khong ro'
    try {
      [void][Windows.ApplicationModel.DataTransfer.Clipboard, Windows.ApplicationModel.DataTransfer, ContentType = WindowsRuntime]
      $res = Wait-Op ([Windows.ApplicationModel.DataTransfer.Clipboard]::GetHistoryItemsAsync()) ([Windows.ApplicationModel.DataTransfer.ClipboardHistoryItemsResult])
      $n = "$($res.Status)/$(@($res.Items).Count) muc"
    } catch { $n = "loi $($_.Exception.GetType().Name)" }
    [Console]::Out.Write("co-van-ban=$([bool]$t); do-dai=$($t.Length); dinh-dang=$fmt; lich-su-WinV=$n")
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
