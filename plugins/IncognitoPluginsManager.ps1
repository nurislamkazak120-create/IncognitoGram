Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$configPath = Join-Path $scriptDir "incognitogram_plugins.json"
if (-not (Test-Path $configPath)) {
    [System.Windows.Forms.MessageBox]::Show("Не найден файл incognitogram_plugins.json!", "IncognitoGram Plugins")
    exit 1
}

$cfg = Get-Content -Path $configPath -Raw -Encoding UTF8 | ConvertFrom-Json

# Liquid Glass Dark Form
$form = New-Object System.Windows.Forms.Form
$form.Text = "IncognitoGram — Менеджер плагинов (@IncognitoStudio)"
$form.Size = New-Object System.Drawing.Size(560, 560)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.Color]::FromArgb(12, 18, 32)
$form.ForeColor = [System.Drawing.Color]::FromArgb(241, 245, 249)
$form.FormBorderStyle = "FixedDialog"
$form.MaximizeBox = $false

$icoPath = Join-Path (Split-Path -Parent $scriptDir) "icons\IncognitoGram.ico"
if (Test-Path $icoPath) { $form.Icon = New-Object System.Drawing.Icon($icoPath) }

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text = "IncognitoGram Plugins"
$lblTitle.Font = New-Object System.Drawing.Font("Segoe UI", 15, [System.Drawing.FontStyle]::Bold)
$lblTitle.ForeColor = [System.Drawing.Color]::FromArgb(125, 211, 252)
$lblTitle.Location = New-Object System.Drawing.Point(20, 15)
$lblTitle.AutoSize = $true
$form.Controls.Add($lblTitle)

$lblSub = New-Object System.Windows.Forms.Label
$lblSub.Text = "Официальный канал: @IncognitoStudio  •  Оптимизированный Liquid Glass"
$lblSub.Font = New-Object System.Drawing.Font("Segoe UI", 9)
$lblSub.ForeColor = [System.Drawing.Color]::FromArgb(148, 163, 184)
$lblSub.Location = New-Object System.Drawing.Point(22, 46)
$lblSub.AutoSize = $true
$form.Controls.Add($lblSub)

$panel = New-Object System.Windows.Forms.Panel
$panel.Location = New-Object System.Drawing.Point(20, 76)
$panel.Size = New-Object System.Drawing.Size(505, 310)
$panel.AutoScroll = $true
$panel.BackColor = [System.Drawing.Color]::FromArgb(20, 29, 47)
$form.Controls.Add($panel)

$checkboxes = @{}
$y = 12
foreach ($p in $cfg.plugins) {
    $cb = New-Object System.Windows.Forms.CheckBox
    $cb.Text = $p.name
    $cb.Checked = [bool]$p.enabled
    $cb.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $cb.ForeColor = [System.Drawing.Color]::FromArgb(241, 245, 249)
    $cb.Location = New-Object System.Drawing.Point(12, $y)
    $cb.Size = New-Object System.Drawing.Size(465, 22)
    $panel.Controls.Add($cb)
    $checkboxes[$p.id] = $cb

    $desc = New-Object System.Windows.Forms.Label
    $desc.Text = $p.description
    $desc.Font = New-Object System.Drawing.Font("Segoe UI", 8.5)
    $desc.ForeColor = [System.Drawing.Color]::FromArgb(148, 163, 184)
    $desc.Location = New-Object System.Drawing.Point(32, ($y + 22))
    $desc.Size = New-Object System.Drawing.Size(450, 34)
    $panel.Controls.Add($desc)

    $y += 62
}

# Local Visual Stars input
$starsPlugin = $cfg.plugins | Where-Object { $_.id -eq "visual_stars_gifts" }
$lblStars = New-Object System.Windows.Forms.Label
$lblStars.Text = "Локальные звёзды (видны только вам):"
$lblStars.Font = New-Object System.Drawing.Font("Segoe UI", 9.5)
$lblStars.Location = New-Object System.Drawing.Point(20, 400)
$lblStars.AutoSize = $true
$form.Controls.Add($lblStars)

$numStars = New-Object System.Windows.Forms.NumericUpDown
$numStars.Minimum = 0
$numStars.Maximum = 9999999
$numStars.Value = if ($starsPlugin) { [decimal]$starsPlugin.settings.visual_stars_balance } else { 5000 }
$numStars.Location = New-Object System.Drawing.Point(275, 398)
$numStars.Size = New-Object System.Drawing.Size(120, 24)
$numStars.BackColor = [System.Drawing.Color]::FromArgb(20, 29, 47)
$numStars.ForeColor = [System.Drawing.Color]::FromArgb(125, 211, 252)
$form.Controls.Add($numStars)

# Buttons
$btnAdd = New-Object System.Windows.Forms.Button
$btnAdd.Text = "+ Установить плагин (.json)"
$btnAdd.Location = New-Object System.Drawing.Point(20, 445)
$btnAdd.Size = New-Object System.Drawing.Size(190, 36)
$btnAdd.FlatStyle = "Flat"
$btnAdd.BackColor = [System.Drawing.Color]::FromArgb(30, 41, 59)
$btnAdd.ForeColor = [System.Drawing.Color]::FromArgb(241, 245, 249)
$btnAdd.Add_Click({
    $ofd = New-Object System.Windows.Forms.OpenFileDialog
    $ofd.Filter = "IncognitoGram Plugin (*.json)|*.json"
    if ($ofd.ShowDialog() -eq "OK") {
        try {
            $newPlug = Get-Content -Path $ofd.FileName -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($newPlug.id -and $newPlug.name) {
                $cfg.plugins += $newPlug
                $cfg | ConvertTo-Json -Depth 10 | Set-Content -Path $configPath -Encoding UTF8
                [System.Windows.Forms.MessageBox]::Show("Плагин «$($newPlug.name)» добавлен! Перезапустите менеджер плагинов.", "IncognitoGram")
            } else {
                [System.Windows.Forms.MessageBox]::Show("Некорректный формат плагина (нужны поля id и name).", "Ошибка")
            }
        } catch {
            [System.Windows.Forms.MessageBox]::Show("Ошибка чтения JSON: $($_.Exception.Message)", "Ошибка")
        }
    }
})
$form.Controls.Add($btnAdd)

$btnSave = New-Object System.Windows.Forms.Button
$btnSave.Text = "Сохранить настройки"
$btnSave.Location = New-Object System.Drawing.Point(345, 445)
$btnSave.Size = New-Object System.Drawing.Size(180, 36)
$btnSave.FlatStyle = "Flat"
$btnSave.BackColor = [System.Drawing.Color]::FromArgb(99, 102, 241)
$btnSave.ForeColor = [System.Drawing.Color]::White
$btnSave.Add_Click({
    foreach ($p in $cfg.plugins) {
        if ($checkboxes.ContainsKey($p.id)) {
            $p.enabled = $checkboxes[$p.id].Checked
        }
        if ($p.id -eq "visual_stars_gifts") {
            $p.settings.visual_stars_balance = [int]$numStars.Value
        }
    }
    $cfg | ConvertTo-Json -Depth 10 | Set-Content -Path $configPath -Encoding UTF8
    [System.Windows.Forms.MessageBox]::Show("Настройки плагинов IncognitoGram сохранены!", "IncognitoGram")
})
$form.Controls.Add($btnSave)

[void]$form.ShowDialog()
