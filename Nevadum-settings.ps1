<#
  Nevadum settings - a small window for your own switches.

  What it does
    * reads Data\Add-On Nevadum\Nevadum-settings.txt, the file that Nevadum.ps1 wrote for you, and shows one line per switch
    * writes only the values you change; your comments and everything else in that file stay as they are
    * can start Nevadum.ps1 (same folder as this script) to put the changes in place
  What it never does
    * touch any other file, use the network, or ask for administrator rights
  A switch appears here when your version of Nevadum has it, and not before.

  Normal use: double-click Nevadum-settings.cmd.      -BmsDir "D:\Falcon BMS 4.38"   if BMS is not found      -Source <folder>   given to Nevadum.ps1 as it is
#>
param([string]$BmsDir, [string]$Source, [switch]$NoWindow)
$ErrorActionPreference = 'Stop'
$utf8 = New-Object Text.UTF8Encoding($false)
$line = '^(\s*)([A-Za-z0-9-]+)(\s*[=:]\s*)([A-Za-z0-9-]+)(\s*(?:#.*)?)$'          # the same lines that Nevadum.ps1 understands

function Get-Usual([string]$v) { $v = $v.ToLowerInvariant(); if ('no', 'false', '0' -contains $v) { 'off' } elseif ('yes', 'true', '1' -contains $v) { 'on' } else { $v } }

function Read-Switches([string]$file) {
  # Nevadum.ps1 writes, above each switch:   # cow = on | off     a few words     The first value is the usual one. Nothing here knows a switch by its name.
  $known = @{}; $seen = [ordered]@{}
  foreach ($l in [IO.File]::ReadAllLines($file, $utf8)) {
    if ($l -match '^#\s*([a-z0-9-]+) = ([a-z0-9-]+(?: \| [a-z0-9-]+)+)\s*(.*)$') { $known[$Matches[1]] = @{ Values = @($Matches[2] -split ' \| '); Words = $Matches[3].Trim() } }
    elseif ($l -match $line) { $seen[$Matches[2].ToLowerInvariant()] = Get-Usual $Matches[4] }              # written twice: the last one counts, as in Nevadum.ps1
  }
  foreach ($n in $seen.Keys) { if ($known.ContainsKey($n)) { $k = $known[$n]
    $v = $seen[$n]; if ($k.Values -notcontains $v) { $v = $k.Values[0] }                                    # a value Nevadum does not know: it uses the usual one
    [pscustomobject]@{ Name = $n; Value = $v; Values = $k.Values; Words = $k.Words } } }
}

function Write-Switches([string]$file, [hashtable]$wanted) {
  $t = [IO.File]::ReadAllText($file, $utf8); $parts = [regex]::Split($t, '(\r?\n)')
  for ($i = 0; $i -lt $parts.Count; $i++) {
    $m = [regex]::Match($parts[$i], $line); if (-not $m.Success) { continue }
    $n = $m.Groups[2].Value.ToLowerInvariant(); if (-not $wanted.ContainsKey($n) -or (Get-Usual $m.Groups[4].Value) -eq $wanted[$n]) { continue }
    $parts[$i] = $m.Groups[1].Value + $m.Groups[2].Value + $m.Groups[3].Value + $wanted[$n] + $m.Groups[5].Value
  }
  $new = -join $parts; if ($new -eq $t) { return $false }
  $tmp = "$file.new"; [IO.File]::WriteAllText($tmp, $new, $utf8); Move-Item $tmp $file -Force; return $true
}

function Find-Settings([string]$dir) {
  if (-not $dir) { foreach ($k in 'HKLM:\SOFTWARE\WOW6432Node\Benchmark Sims\Falcon BMS 4.38', 'HKLM:\SOFTWARE\Benchmark Sims\Falcon BMS 4.38') { if (Test-Path $k) { $dir = (Get-ItemProperty $k).baseDir; break } } }
  if (-not $dir) { throw "Falcon BMS 4.38 was not found. Start again with:`r`n.\Nevadum-settings.ps1 -BmsDir `"D:\your folder\Falcon BMS 4.38`"" }
  $f = Join-Path $dir 'Data\Add-On Nevadum\Nevadum-settings.txt'
  if (-not (Test-Path -LiteralPath $f)) { throw "Your settings file is not there yet:`r`n$f`r`n`r`nRun Nevadum.cmd once (version 0.2.4 or later): it writes the file." }
  [pscustomobject]@{ Bms = $dir; File = $f }
}

function New-SettingsWindow($where, [string]$source) {
  Add-Type -AssemblyName System.Windows.Forms, System.Drawing; [Windows.Forms.Application]::EnableVisualStyles()
  $state = @{ Where = $where; Source = $source; Rows = @(); Script = (Join-Path $PSScriptRoot 'Nevadum.ps1') }
  $f = New-Object Windows.Forms.Form -Property @{ Text = 'Nevadum settings'; FormBorderStyle = 'FixedDialog'; MaximizeBox = $false; StartPosition = 'CenterScreen'; Font = (New-Object Drawing.Font('Segoe UI', 10)); AutoScaleMode = 'Font'; BackColor = [Drawing.Color]::White }
  $f.Tag = $state; $y = 16
  $f.Controls.Add((New-Object Windows.Forms.Label -Property @{ Text = 'What do you want to see?'; Location = "18,$y"; AutoSize = $true; Font = (New-Object Drawing.Font('Segoe UI', 13)) })); $y += 40
  foreach ($s in Read-Switches $where.File) {
    $title = ($s.Name -split '-' | ForEach-Object { if ($_.Length -gt 2) { $_.Substring(0, 1).ToUpperInvariant() + $_.Substring(1) } else { $_ } }) -join ' '      # pont-du-gard: Pont du Gard
    if ($s.Values.Count -eq 2 -and $s.Values -contains 'on' -and $s.Values -contains 'off') { $c = New-Object Windows.Forms.CheckBox -Property @{ Text = $title; Checked = ($s.Value -eq 'on'); Location = "20,$y"; Size = '130,26' } }
    else {
      $f.Controls.Add((New-Object Windows.Forms.Label -Property @{ Text = $title; Location = "20,$($y + 3)"; Size = '60,24' }))
      $c = New-Object Windows.Forms.ComboBox -Property @{ DropDownStyle = 'DropDownList'; Location = "82,$y"; Size = '80,26' }; $c.Items.AddRange([object[]]$s.Values); $c.SelectedItem = $s.Value }
    $c.Name = $s.Name; $f.Controls.Add($c); $state.Rows += $c
    $w = New-Object Windows.Forms.Label -Property @{ Text = $s.Words; Location = "168,$($y + 3)"; MaximumSize = '390,0'; AutoSize = $true; ForeColor = [Drawing.Color]::DimGray; UseMnemonic = $false }
    $f.Controls.Add($w); $y += [Math]::Max(34, $w.PreferredHeight + 14)
  }
  if (-not $state.Rows.Count) { $f.Controls.Add((New-Object Windows.Forms.Label -Property @{ Text = 'No switch found in your settings file. Run Nevadum.cmd once: it adds the ones your version has.'; Location = "20,$y"; MaximumSize = '540,0'; AutoSize = $true })); $y += 50 }
  $y += 6; $say = New-Object Windows.Forms.Label -Property @{ Name = 'say'; Text = 'Nevadum puts your choice in place the next time it runs, with BMS closed.'; Location = "20,$y"; Size = '540,40'; ForeColor = [Drawing.Color]::DimGray }; $f.Controls.Add($say); $y += 46
  $apply = New-Object Windows.Forms.Button -Property @{ Name = 'apply'; Text = 'Save and apply'; Location = "20,$y"; Size = '150,34'; Enabled = [bool]$state.Rows.Count }
  $save = New-Object Windows.Forms.Button -Property @{ Name = 'save'; Text = 'Save only'; Location = "180,$y"; Size = '110,34'; Enabled = [bool]$state.Rows.Count }
  $close = New-Object Windows.Forms.Button -Property @{ Name = 'close'; Text = 'Close'; Location = "450,$y"; Size = '110,34'; DialogResult = 'Cancel' }
  $f.Controls.AddRange(@($apply, $save, $close)); $f.CancelButton = $close; $f.ClientSize = "580,$($y + 50)"
  $save.Add_Click({ $null = Save-Window $this.FindForm() }); $apply.Add_Click({ $w = $this.FindForm(); if (Save-Window $w) { Start-Nevadum $w } })
  return $f
}

function Save-Window($f) {
  $say = $f.Controls['say']; $want = @{}; foreach ($c in $f.Tag.Rows) { $want[$c.Name] = if ($c -is [Windows.Forms.CheckBox]) { if ($c.Checked) { 'on' } else { 'off' } } else { [string]$c.SelectedItem } }
  try { $done = Write-Switches $f.Tag.Where.File $want; $say.ForeColor = [Drawing.Color]::DarkGreen; $say.Text = $(if ($done) { 'Saved. Close BMS, then run Nevadum.cmd to put it in place.' } else { 'Nothing to save: this is already your choice.' }); return $true }
  catch { $say.ForeColor = [Drawing.Color]::Firebrick; $say.Text = "Not saved: $($_.Exception.Message)"; return $false }
}

function Start-Nevadum($f) {
  # Nevadum.ps1 opens in its own window: it says what will change, asks before doing it, and refuses while BMS is running.
  $say = $f.Controls['say']
  if (-not (Test-Path -LiteralPath $f.Tag.Script)) { $say.ForeColor = [Drawing.Color]::Firebrick; $say.Text = 'Saved, but Nevadum.ps1 is not in this folder: put both files together, or run Nevadum.cmd yourself.'; return }
  $a = "-NoProfile -ExecutionPolicy Bypass -NoExit -File `"$($f.Tag.Script)`" -BmsDir `"$($f.Tag.Where.Bms.TrimEnd('\'))`""; if ($f.Tag.Source) { $a += " -Source `"$($f.Tag.Source.TrimEnd('\'))`"" }
  $f.Tag.Started = Start-Process powershell -ArgumentList $a -PassThru; $say.Text = 'Saved. Nevadum is running in the other window: answer its question there.'
}

if ($NoWindow) { return }          # for our tests: the functions, without the window
try { [void](New-SettingsWindow (Find-Settings $BmsDir) $Source).ShowDialog() }
catch { Add-Type -AssemblyName System.Windows.Forms; [void][Windows.Forms.MessageBox]::Show($_.Exception.Message, 'Nevadum settings', 'OK', 'Information') }
