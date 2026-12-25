# GAMIFY - text-only PowerShell terminal adventure
# Run: .\gamify.ps1

$ErrorActionPreference = 'Stop'
$save = Join-Path $PSScriptRoot 'gamify-save.json'
$player = [ordered]@{
    Name = 'Player'; Level = 1; XP = 0; Gold = 25
    HP = 100; MaxHP = 100; Potions = 2; Wins = 0
    Explores = 0; Quests = @()
}

function Save-Game {
    $player | ConvertTo-Json | Set-Content -LiteralPath $save -Encoding UTF8
    Write-Host 'Progress saved.' -ForegroundColor Green
}
function Add-XP([int]$amount) {
    $player.XP += $amount
    while ($player.XP -ge ($player.Level * 100)) {
        $player.XP -= ($player.Level * 100)
        $player.Level++
        $player.MaxHP += 10
        $player.HP = $player.MaxHP
        Write-Host "LEVEL UP! You reached level $($player.Level)." -ForegroundColor Magenta
    }
}
function Status {
    Write-Host ''
    Write-Host " $($player.Name) | LEVEL $($player.Level) | XP $($player.XP)/$($player.Level * 100)" -ForegroundColor Cyan
    Write-Host " HP $($player.HP)/$($player.MaxHP) | GOLD $($player.Gold) | POTIONS $($player.Potions)" -ForegroundColor Yellow
}
function Quests {
    Write-Host ''
    Write-Host 'QUEST BOARD' -ForegroundColor Yellow
    foreach ($q in @(
        @{ Id='explore'; Name='First Steps'; Goal='Explore once'; Reward='40 XP + 10 gold' },
        @{ Id='win'; Name='Monster Hunter'; Goal='Win a battle'; Reward='60 XP + 15 gold' }
    )) {
        $mark = if ($player.Quests -contains $q.Id) { '[DONE]' } else { '[OPEN]' }
        Write-Host "$mark $($q.Name) - $($q.Goal) ($($q.Reward))"
    }
}
function Complete-Quest([string]$id) {
    if ($player.Quests -contains $id) { return }
    $player.Quests = @($player.Quests) + $id
    if ($id -eq 'explore') { Add-XP 40; $player.Gold += 10 }
    if ($id -eq 'win') { Add-XP 60; $player.Gold += 15 }
    Write-Host 'QUEST COMPLETE!' -ForegroundColor Green
}
function Explore {
    $player.Explores++
    $place = Get-Random -InputObject @('Whispering Woods','Old Clocktower','Mossy Trail','Forgotten Library')
    Write-Host "You explore the $place..." -ForegroundColor Cyan
    switch (Get-Random -Minimum 1 -Maximum 5) {
        1 { $loot = Get-Random -Minimum 5 -Maximum 21; $player.Gold += $loot; Write-Host "You found $loot gold!" -ForegroundColor Yellow }
        2 { Add-XP 25; Write-Host 'You discover an ancient journal.' }
        3 { $heal = [Math]::Min(20, $player.MaxHP - $player.HP); $player.HP += $heal; Write-Host "A rest restores $heal HP." -ForegroundColor Green }
        4 { Write-Host 'A friendly traveller shares a map. You gain 10 gold.'; $player.Gold += 10 }
    }
    Complete-Quest 'explore'
}
function Battle {
    $enemy = Get-Random -InputObject @(
        @{ Name='Training Slime'; HP=35; Power=8; XP=25; Gold=8 },
        @{ Name='Cave Bat'; HP=45; Power=11; XP=32; Gold=11 },
        @{ Name='Stone Golem'; HP=65; Power=14; XP=45; Gold=16 }
    )
    $ehp = $enemy.HP
    Write-Host "A $($enemy.Name) appears!" -ForegroundColor Red
    while ($ehp -gt 0 -and $player.HP -gt 0) {
        Write-Host "You: $($player.HP) HP | $($enemy.Name): $ehp HP"
        $move = (Read-Host '[A]ttack [P]otion [R]etreat').ToUpperInvariant()
        if ($move -eq 'R') { Write-Host 'You retreat.'; return }
        if ($move -eq 'P') {
            if ($player.Potions -lt 1 -or $player.HP -eq $player.MaxHP) { Write-Host 'Potion unavailable.'; continue }
            $player.Potions--
            $heal = [Math]::Min(35, $player.MaxHP - $player.HP)
            $player.HP += $heal
            Write-Host "Potion restores $heal HP." -ForegroundColor Green
        } elseif ($move -eq 'A') {
            $damage = Get-Random -Minimum 12 -Maximum 25
            $ehp -= $damage
            Write-Host "You deal $damage damage." -ForegroundColor Cyan
            if ($ehp -le 0) { break }
        } else { Write-Host 'Choose A, P, or R.' -ForegroundColor Yellow; continue }
        $hit = Get-Random -Minimum 3 -Maximum ($enemy.Power + 4)
        $player.HP = [Math]::Max(0, $player.HP - $hit)
        Write-Host "The enemy deals $hit damage." -ForegroundColor Red
    }
    if ($player.HP -le 0) {
        $player.HP = [Math]::Max(1, [int]($player.MaxHP / 2))
        $lost = [Math]::Min(10, $player.Gold); $player.Gold -= $lost
        Write-Host "Defeated! You recover at the hub and drop $lost gold." -ForegroundColor Yellow
        return
    }
    $player.Wins++; $player.Gold += $enemy.Gold
    Add-XP $enemy.XP
    Write-Host "Victory! You earn $($enemy.Gold) gold." -ForegroundColor Green
    Complete-Quest 'win'
}
function Shop {
    while ($true) {
        Write-Host "MERCHANT | GOLD: $($player.Gold)" -ForegroundColor Yellow
        Write-Host '[1] Potion (+35 HP in battle) - 15 gold'
        Write-Host '[2] Training (+20 XP) - 20 gold'
        Write-Host '[3] Reinforced gear (+10 max HP) - 35 gold'
        Write-Host '[0] Leave'
        switch (Read-Host 'Buy') {
            '1' { if ($player.Gold -ge 15) { $player.Gold -= 15; $player.Potions++ } else { Write-Host 'Not enough gold.' } }
            '2' { if ($player.Gold -ge 20) { $player.Gold -= 20; Add-XP 20 } else { Write-Host 'Not enough gold.' } }
            '3' { if ($player.Gold -ge 35) { $player.Gold -= 35; $player.MaxHP += 10; $player.HP += 10 } else { Write-Host 'Not enough gold.' } }
            '0' { return }
            default { Write-Host 'Choose 0, 1, 2, or 3.' }
        }
    }
}

Clear-Host
Write-Host '============================================' -ForegroundColor Cyan
Write-Host '              G A M I F Y' -ForegroundColor Cyan
Write-Host '       YOUR TERMINAL. YOUR WORLD.' -ForegroundColor DarkCyan
Write-Host '============================================' -ForegroundColor Cyan
if (Test-Path -LiteralPath $save) {
    try {
        $loaded = Get-Content -LiteralPath $save -Raw | ConvertFrom-Json
        foreach ($key in $player.Keys) { if ($null -ne $loaded.$key) { $player[$key] = $loaded.$key } }
        $player.Quests = @($player.Quests)
        Write-Host 'Save loaded.' -ForegroundColor Green
    } catch { Write-Host 'Save could not be loaded; starting fresh.' -ForegroundColor Yellow }
}
$name = Read-Host "Adventurer name [$($player.Name)]"
if (-not [string]::IsNullOrWhiteSpace($name)) { $player.Name = $name }
Write-Host "Welcome, $($player.Name). Type help to begin." -ForegroundColor Green

$running = $true
while ($running) {
    Write-Host ''
    $command = (Read-Host "$($player.Name) [Lv.$($player.Level)] >").Trim().ToLowerInvariant()
    switch ($command) {
        'help' {
            Write-Host 'COMMANDS: help, status, explore, battle, quests, shop, inventory, save, profile, clear, quit'
            Write-Host 'Battle: A = attack, P = potion, R = retreat.'
        }
        'status' { Status }
        'explore' { Explore }
        'battle' { Battle }
        'quests' { Quests }
        'shop' { Shop }
        'inventory' { Write-Host "Potions: $($player.Potions)"; Write-Host 'Worn Adventurer Boots' }
        'profile' { Status; Write-Host "Battles won: $($player.Wins) | Places explored: $($player.Explores) | Quests: $($player.Quests.Count)" }
        'save' { Save-Game }
        'clear' { Clear-Host; Write-Host 'G A M I F Y' -ForegroundColor Cyan }
        'quit' { Save-Game; $running = $false }
        '' { }
        default { Write-Host 'Unknown command. Type help.' -ForegroundColor Yellow }
    }
}
Write-Host 'Thanks for playing GAMIFY!' -ForegroundColor Cyan
