#requires -Version 5.1
<#
GAMIFY: THE SHATTERED REALMS
A self-contained terminal RPG. Run with .\gamify.ps1
#>
Set-StrictMode -Version 2
$ErrorActionPreference = 'Stop'
$script:SavePath = Join-Path $PSScriptRoot 'gamify-save.json'
$script:BackupPath = Join-Path $PSScriptRoot 'gamify-save.backup.json'
$script:Running = $true

function New-Player {
    @{
        Name='Adventurer'; Level=1; XP=0; SkillPoints=0; HP=100; MaxHP=100; Gold=45
        Potions=3; Wins=0; Losses=0; Explores=0; CriticalHits=0; DamageDealt=0
        Region='Greenhollow'; Location='Town Square'; Day=1
        Weapon='Worn Sword'; Armor='Traveler Coat'
        Materials=@{Herb=0;Ore=0;Hide=0;Crystal=0}; Inventory=@{}
        Skills=@{Power=0;Vitality=0;Scavenger=0}
        Quests=@{}; Achievements=@{}; Bestiary=@{}; Discovered=@('Greenhollow')
        Journal=@(); Settings=@{Autosave=$true}
    }
}
function Get-Regions {
    @{
        Greenhollow=@{Level=1;Resource='Herb';Places=@('Mosslight Grove','Whispering Creek','Old Watchtower');Enemies=@('Moss Slime','Wild Boar','Thornling');Description='A quiet woodland with restless paths.'}
        AshenPass=@{Level=4;Resource='Ore';Places=@('Cinder Road','Collapsed Mine','Ember Shrine');Enemies=@('Ash Wolf','Cave Raider','Coal Wisp');Description='A scorched mountain pass full of old machinery.'}
        Frostmere=@{Level=7;Resource='Hide';Places=@('Glasslake Shore','Pinegrave','Frostbound Gate');Enemies=@('Frost Lynx','Ice Revenant','Snow Troll');Description='A frozen frontier where the wind carries whispers.'}
        Starfall=@{Level=10;Resource='Crystal';Places=@('Shattered Observatory','Fallen Causeway','Astral Garden');Enemies=@('Void Mote','Rift Stalker','Crystal Sentinel');Description='A fractured place where the sky touches the earth.'}
    }
}
function Get-Enemies {
    @{
        'Moss Slime'=@{HP=35;ATK=8;DEF=0;XP=28;Gold=12;Type='Slime'}
        'Wild Boar'=@{HP=48;ATK=11;DEF=1;XP=38;Gold=17;Type='Beast'}
        'Thornling'=@{HP=43;ATK=12;DEF=2;XP=42;Gold=19;Type='Plant'}
        'Ash Wolf'=@{HP=80;ATK=16;DEF=3;XP=68;Gold=31;Type='Beast'}
        'Cave Raider'=@{HP=95;ATK=18;DEF=4;XP=78;Gold=39;Type='Humanoid'}
        'Coal Wisp'=@{HP=70;ATK=21;DEF=2;XP=84;Gold=36;Type='Spirit'}
        'Frost Lynx'=@{HP=120;ATK=24;DEF=5;XP=110;Gold=50;Type='Beast'}
        'Ice Revenant'=@{HP=140;ATK=26;DEF=7;XP=125;Gold=58;Type='Undead'}
        'Snow Troll'=@{HP=175;ATK=29;DEF=8;XP=150;Gold=65;Type='Giant'}
        'Void Mote'=@{HP=195;ATK=32;DEF=9;XP=180;Gold=78;Type='Void'}
        'Rift Stalker'=@{HP=225;ATK=36;DEF=11;XP=205;Gold=95;Type='Void'}
        'Crystal Sentinel'=@{HP=280;ATK=39;DEF=14;XP=250;Gold=120;Type='Construct'}
        'The Hollow King'=@{HP=540;ATK=46;DEF=18;XP=700;Gold=500;Type='Boss'}
    }
}
function Get-Weapons {
    @{ 'Worn Sword'=@{ATK=4;Cost=0}; 'Iron Sword'=@{ATK=9;Cost=85}; 'Hunter Spear'=@{ATK=14;Cost=160}; 'Moonsteel Blade'=@{ATK=20;Cost=310}; 'Emberfang'=@{ATK=28;Cost=575} }
}
function Get-Armors {
    @{ 'Traveler Coat'=@{DEF=1;Cost=0}; 'Leather Armor'=@{DEF=3;Cost=80}; 'Iron Mail'=@{DEF=6;Cost=180}; 'Warden Plate'=@{DEF=10;Cost=360}; 'Starweave'=@{DEF=14;Cost=620} }
}
function Get-XPGoal { [int](100 + (($script:P.Level - 1) * 65) + [Math]::Pow(($script:P.Level - 1),2) * 12) }
function Add-XP([int]$Amount) {
    $script:P.XP += $Amount
    while($script:P.XP -ge (Get-XPGoal)) {
        $script:P.XP -= (Get-XPGoal); $script:P.Level++; $script:P.SkillPoints++
        $script:P.MaxHP += 12; $script:P.HP=$script:P.MaxHP
        Write-Host "LEVEL UP! You are now level $($script:P.Level). +12 max HP and +1 skill point." -ForegroundColor Magenta
        Add-Log "Reached level $($script:P.Level)."
    }
}
function Add-Log([string]$Message) {
    $script:P.Journal=@($script:P.Journal)+@("[Day $($script:P.Day)] $Message")
    if($script:P.Journal.Count -gt 60){$script:P.Journal=@($script:P.Journal | Select-Object -Last 60)}
}
function Save-Game {
    try {
        if(Test-Path $script:SavePath){Copy-Item $script:SavePath $script:BackupPath -Force}
        $script:P | ConvertTo-Json -Depth 12 | Set-Content -LiteralPath $script:SavePath -Encoding UTF8
        Write-Host 'Progress saved.' -ForegroundColor Green
    } catch {Write-Host "Save failed: $($_.Exception.Message)" -ForegroundColor Red}
}
function ConvertTo-HashtableDeep($Value) {
    if($null -eq $Value){return $null}
    if($Value -is [System.Array]){
        $items=@();foreach($item in $Value){$items += ,(ConvertTo-HashtableDeep $item)}
        return ,$items
    }
    if($Value -is [System.Collections.IDictionary]){
        $result=@{};foreach($key in $Value.Keys){$result[$key]=ConvertTo-HashtableDeep $Value[$key]}
        return $result
    }
    if($Value -is [System.Management.Automation.PSCustomObject]){
        $result=@{};foreach($property in $Value.PSObject.Properties){$result[$property.Name]=ConvertTo-HashtableDeep $property.Value}
        return $result
    }
    return $Value
}
function Load-Game {
    if(-not(Test-Path $script:SavePath)){return $false}
    foreach($path in @($script:SavePath,$script:BackupPath)){
        if(-not(Test-Path $path)){continue}
        try {
            $loaded=Get-Content -LiteralPath $path -Raw | ConvertFrom-Json
            $base=New-Player
            foreach($key in $base.Keys){if($null -ne $loaded.PSObject.Properties[$key]){$base[$key]=ConvertTo-HashtableDeep $loaded.$key}}
            foreach($key in @('Materials','Inventory','Skills','Quests','Achievements','Bestiary','Settings')){if($null -eq $base[$key]){$base[$key]=@{}}}
            $script:P=$base
            if($path -eq $script:BackupPath){Write-Host 'Recovered from backup save.' -ForegroundColor Yellow}
            return $true
        } catch { }
    }
    Write-Host 'Save files could not be read. Starting a new adventure.' -ForegroundColor Yellow
    return $false
}
function Auto-Save {if($script:P.Settings.Autosave){Save-Game}}
function Header([string]$Text) {
    Write-Host ''; Write-Host ('='*58) -ForegroundColor Cyan
    Write-Host "  $Text" -ForegroundColor Cyan; Write-Host ('='*58) -ForegroundColor Cyan
}
function Get-WeaponATK {$items=Get-Weapons;return [int]$items[$script:P.Weapon].ATK}
function Get-ArmorDEF {$items=Get-Armors;return [int]$items[$script:P.Armor].DEF}
function Status {
    Header 'CHARACTER STATUS'
    Write-Host "$($script:P.Name) | Level $($script:P.Level) | Day $($script:P.Day)" -ForegroundColor Cyan
    Write-Host "HP $($script:P.HP)/$($script:P.MaxHP) | XP $($script:P.XP)/$(Get-XPGoal) | Gold $($script:P.Gold)"
    Write-Host "Weapon: $($script:P.Weapon) (+$(Get-WeaponATK) ATK) | Armor: $($script:P.Armor) (+$(Get-ArmorDEF) DEF)"
    Write-Host "Wins: $($script:P.Wins) | Losses: $($script:P.Losses) | Explores: $($script:P.Explores) | Critical hits: $($script:P.CriticalHits)"
    Write-Host "Skill points: $($script:P.SkillPoints) | Region: $($script:P.Region)"
}
function Unlock-Achievement([string]$Id,[string]$Name,[int]$Reward) {
    if($script:P.Achievements.ContainsKey($Id)){return}
    $script:P.Achievements[$Id]=$true; $script:P.Gold += $Reward
    Write-Host "ACHIEVEMENT: $Name (+$Reward gold)" -ForegroundColor Yellow
    Add-Log "Achievement unlocked: $Name."
}
function Check-Achievements {
    if($script:P.Wins -ge 1){Unlock-Achievement 'first' 'First Victory' 20}
    if($script:P.Explores -ge 10){Unlock-Achievement 'wanderer' 'Wanderer' 50}
    if($script:P.Level -ge 5){Unlock-Achievement 'veteran' 'Veteran' 75}
    if($script:P.Bestiary.Count -ge 8){Unlock-Achievement 'scholar' 'Field Scholar' 70}
    if($script:P.CriticalHits -ge 10){Unlock-Achievement 'critical' 'Sharp Eye' 50}
    if($script:P.Bestiary.ContainsKey('The Hollow King')){Unlock-Achievement 'king' 'King Slayer' 300}
}
function Get-Quests {
    @{
        first=@{Name='A New Beginning';Text='Explore once';XP=45;Gold=25;Done=($script:P.Explores -ge 1)}
        hunter=@{Name='Local Trouble';Text='Win three battles';XP=90;Gold=55;Done=($script:P.Wins -ge 3)}
        gather=@{Name='Gatherer';Text='Collect five materials';XP=80;Gold=45;Done=((@($script:P.Materials.Values)|Measure-Object -Sum).Sum -ge 5)}
        far=@{Name='Farther Afield';Text='Discover Ashen Pass';XP=120;Gold=75;Done=($script:P.Discovered -contains 'AshenPass')}
        champion=@{Name='Proven Champion';Text='Win ten battles';XP=220;Gold=150;Done=($script:P.Wins -ge 10)}
        legend=@{Name='The Shattered Crown';Text='Defeat the Hollow King';XP=500;Gold=400;Done=($script:P.Achievements.ContainsKey('king'))}
    }
}
function Check-Quests {
    foreach($entry in (Get-Quests).GetEnumerator()){
        if($entry.Value.Done -and -not $script:P.Quests.ContainsKey($entry.Key)){
            $script:P.Quests[$entry.Key]=$true; $script:P.Gold += $entry.Value.Gold
            Add-XP $entry.Value.XP
            Write-Host "QUEST COMPLETE: $($entry.Value.Name) (+$($entry.Value.Gold) gold)" -ForegroundColor Green
        }
    }
}
function Explore {
    $region=(Get-Regions)[$script:P.Region]
    $place=Get-Random -InputObject $region.Places
    $script:P.Location=$place; $script:P.Explores++
    Header "EXPLORING: $place"
    Write-Host $region.Description -ForegroundColor DarkCyan
    $roll=Get-Random -Minimum 1 -Maximum 101
    if($roll -le 25){
        $gold=Get-Random -Minimum 8 -Maximum 28; $script:P.Gold += $gold
        Write-Host "You found a coin pouch: +$gold gold." -ForegroundColor Yellow
    } elseif($roll -le 48){
        $mat=$region.Resource; $bonus=if($script:P.Skills.Scavenger -gt 0 -and (Get-Random -Minimum 1 -Maximum 101) -le ($script:P.Skills.Scavenger*10)){2}else{1}
        $script:P.Materials[$mat]=[int]$script:P.Materials[$mat]+$bonus
        Write-Host "Gathered $bonus $mat." -ForegroundColor Green
    } elseif($roll -le 65){
        $heal=[Math]::Min(24,$script:P.MaxHP-$script:P.HP);$script:P.HP += $heal
        Write-Host "A peaceful rest restores $heal HP." -ForegroundColor Green
    } elseif($roll -le 88){
        Write-Host 'Something moves in the undergrowth...'; Battle
    } else {
        Add-XP 25; Write-Host 'You uncover an old travel journal. +25 XP.' -ForegroundColor Magenta
    }
    Add-Log "Explored $place."; Check-Quests; Check-Achievements; Auto-Save
}
function Travel {
    Header 'WORLD MAP'
    $regions=Get-Regions; $i=1; $map=@{}
    foreach($entry in $regions.GetEnumerator()){
        $r=$entry.Value;$state=if($script:P.Level -lt $r.Level){'LOCKED'}elseif($script:P.Discovered -contains $entry.Key){'DISCOVERED'}else{'AVAILABLE'}
        Write-Host "[$i] $($entry.Key) - level $($r.Level)+ - $state"
        Write-Host "    $($r.Description)" -ForegroundColor DarkGray
        $map["$i"]=$entry.Key;$i++
    }
    Write-Host '[0] Stay';$choice=Read-Host 'Destination'
    if($choice -eq '0'){return}
    if(-not $map.ContainsKey($choice)){Write-Host 'Invalid destination.';return}
    $target=$map[$choice];if($script:P.Level -lt $regions[$target].Level){Write-Host "Reach level $($regions[$target].Level) first." -ForegroundColor Yellow;return}
    $script:P.Region=$target;$script:P.Location='Trailhead';$script:P.Day++
    if($script:P.Discovered -notcontains $target){$script:P.Discovered=@($script:P.Discovered)+$target}
    Add-Log "Travelled to $target.";Write-Host "You arrived in $target." -ForegroundColor Green
    Check-Quests;Auto-Save
}
function Battle {
    param([string]$EnemyName)
    if(-not $EnemyName){$EnemyName=Get-Random -InputObject (Get-Regions)[$script:P.Region].Enemies}
    $enemy=(Get-Enemies)[$EnemyName];$hp=[int]$enemy.HP;$guard=$false
    Header "BATTLE: $EnemyName"
    while($hp -gt 0 -and $script:P.HP -gt 0){
        Write-Host "You $($script:P.HP)/$($script:P.MaxHP) HP | $EnemyName $hp/$($enemy.HP) HP" -ForegroundColor Cyan
        Write-Host '[A]ttack [P]otion [G]uard [R]etreat'
        $move=(Read-Host 'Move').Trim().ToUpperInvariant()
        switch($move){
            'A' {
                $damage=[Math]::Max(1,(Get-Random -Minimum 9 -Maximum 18)+(Get-WeaponATK)+($script:P.Skills.Power*2)-[int]$enemy.DEF)
                if((Get-Random -Minimum 1 -Maximum 101) -le (5+$script:P.Skills.Power*2)){$damage=[int]($damage*1.7);$script:P.CriticalHits++;Write-Host 'CRITICAL HIT!' -ForegroundColor Yellow}
                $hp-=$damage;$script:P.DamageDealt+=$damage;Write-Host "You dealt $damage damage." -ForegroundColor Green
            }
            'P' {
                if($script:P.Potions -lt 1 -or $script:P.HP -ge $script:P.MaxHP){Write-Host 'Potion unavailable.' -ForegroundColor Yellow;continue}
                $script:P.Potions--;$heal=[Math]::Min((42+($script:P.Skills.Alchemy*8)),$script:P.MaxHP-$script:P.HP);$script:P.HP+=$heal
                Write-Host "Restored $heal HP." -ForegroundColor Green
            }
            'G' {$guard=$true;Write-Host 'You brace for the next attack.' -ForegroundColor Cyan}
            'R' {if((Get-Random -Minimum 1 -Maximum 101) -le 65){Write-Host 'You escaped.' -ForegroundColor Yellow;return}else{Write-Host 'Escape failed.'}}
            default {Write-Host 'Choose A, P, G, or R.' -ForegroundColor Yellow;continue}
        }
        if($hp -le 0){break}
        $hit=[Math]::Max(1,(Get-Random -Minimum ([Math]::Max(2,$enemy.ATK-4)) -Maximum ($enemy.ATK+5))-(Get-ArmorDEF))
        if($guard){$hit=[int][Math]::Ceiling($hit/2);$guard=$false}
        $script:P.HP=[Math]::Max(0,$script:P.HP-$hit)
        Write-Host "$EnemyName hits for $hit." -ForegroundColor Red
    }
    if($hp -le 0){
        $script:P.Wins++;$script:P.Gold += $enemy.Gold;Add-XP $enemy.XP
        $script:P.Bestiary[$EnemyName]=[int]$script:P.Bestiary[$EnemyName]+1
        $resource=(Get-Regions)[$script:P.Region].Resource
        if((Get-Random -Minimum 1 -Maximum 101) -le 35){$script:P.Materials[$resource]=[int]$script:P.Materials[$resource]+1;Write-Host "Salvaged 1 $resource."}
        Write-Host "Victory! +$($enemy.Gold) gold." -ForegroundColor Green;Add-Log "Defeated $EnemyName."
    } else {
        $script:P.Losses++;$lost=[Math]::Min(20,$script:P.Gold);$script:P.Gold-=$lost
        $script:P.HP=[Math]::Max(1,[int]($script:P.MaxHP*0.55));$script:P.Location='Town Square'
        Write-Host "You were rescued. Recovery cost: $lost gold." -ForegroundColor Yellow
    }
    Check-Quests;Check-Achievements;Auto-Save
}
function Show-Quests {
    Header 'QUEST BOARD'
    foreach($entry in (Get-Quests).GetEnumerator()){
        $q=$entry.Value;$mark=if($script:P.Quests.ContainsKey($entry.Key)){'[DONE]'}else{'[OPEN]'}
        Write-Host "$mark $($q.Name) - $($q.Text) | Reward: $($q.XP) XP, $($q.Gold) gold"
    }
}
function Shop {
    $stock=@(
        @{Name='Potion';Cost=22;Kind='potion'},@{Name='Iron Sword';Cost=85;Kind='weapon'},
        @{Name='Leather Armor';Cost=80;Kind='armor'},@{Name='Hunter Spear';Cost=160;Kind='weapon'},
        @{Name='Iron Mail';Cost=180;Kind='armor'},@{Name='Moonsteel Blade';Cost=310;Kind='weapon'},
        @{Name='Warden Plate';Cost=360;Kind='armor'},@{Name='Emberfang';Cost=575;Kind='weapon'},
        @{Name='Starweave';Cost=620;Kind='armor'}
    )
    while($true){
        Header "MERCHANT - $($script:P.Gold) GOLD";for($i=0;$i -lt $stock.Count;$i++){Write-Host "[$($i+1)] $($stock[$i].Name) - $($stock[$i].Cost) gold"};Write-Host '[0] Leave'
        $c=Read-Host 'Buy';if($c -eq '0'){return}
        $n=0;if(-not [int]::TryParse($c,[ref]$n) -or $n -lt 1 -or $n -gt $stock.Count){Write-Host 'Invalid choice.';continue}
        $item=$stock[$n-1];if($script:P.Gold -lt $item.Cost){Write-Host 'Not enough gold.';continue}
        $script:P.Gold-=$item.Cost
        if($item.Kind -eq 'potion'){$script:P.Potions++}
        elseif($item.Kind -eq 'weapon'){$script:P.Weapon=$item.Name;Write-Host "Equipped $($item.Name)."}
        else{$script:P.Armor=$item.Name;Write-Host "Equipped $($item.Name)."}
        Auto-Save
    }
}
function Craft {
    Header 'CRAFTING BENCH'
    Write-Host '[1] Potion: 2 Herb + 1 Hide'
    Write-Host '[2] Elixir: 2 Crystal + 2 Herb (sells for 45 gold)'
    Write-Host '[0] Leave'
    $c=Read-Host 'Recipe'
    $cost=@{};$result=''
    switch($c){'1'{$cost=@{Herb=2;Hide=1};$result='potion'}'2'{$cost=@{Crystal=2;Herb=2};$result='elixir'}'0'{return}default{Write-Host 'Unknown recipe.';return}}
    foreach($m in $cost.Keys){if($script:P.Materials[$m] -lt $cost[$m]){Write-Host "Not enough $m.";return}}
    foreach($m in $cost.Keys){$script:P.Materials[$m]-=$cost[$m]}
    if($result -eq 'potion'){$script:P.Potions++;Write-Host 'Potion crafted.' -ForegroundColor Green}
    else{$script:P.Inventory['Elixir']=[int]$script:P.Inventory['Elixir']+1;Write-Host 'Elixir crafted.' -ForegroundColor Green}
    Auto-Save
}
function Skills {
    while($true){
        Header "SKILL TREE - $($script:P.SkillPoints) POINTS"
        Write-Host "[1] Power $($script:P.Skills.Power)/5 - +2 attack per rank"
        Write-Host "[2] Vitality $($script:P.Skills.Vitality)/5 - +10 max HP per rank"
        Write-Host "[3] Scavenger $($script:P.Skills.Scavenger)/5 - improved gathering"
        Write-Host '[0] Back';$c=Read-Host 'Upgrade';if($c -eq '0'){return}
        $key=switch($c){'1'{'Power'}'2'{'Vitality'}'3'{'Scavenger'}default{''}}
        if(-not$key){continue};if($script:P.SkillPoints -lt 1){Write-Host 'No skill points.';continue}
        if($script:P.Skills[$key] -ge 5){Write-Host 'Skill is maxed.';continue}
        $script:P.SkillPoints--;$script:P.Skills[$key]++
        if($key -eq 'Vitality'){$script:P.MaxHP+=10;$script:P.HP+=10}
        Write-Host "$key upgraded." -ForegroundColor Green;Auto-Save
    }
}
function Inventory {
    Header 'INVENTORY'
    Write-Host "Weapon: $($script:P.Weapon) | Armor: $($script:P.Armor)"
    Write-Host "Potions: $($script:P.Potions)"
    foreach($m in $script:P.Materials.Keys){Write-Host "$m : $($script:P.Materials[$m])"}
    foreach($item in $script:P.Inventory.Keys){Write-Host "$item x$($script:P.Inventory[$item])"}
}
function Use-Items {
    Header 'USE ITEMS';Write-Host '[1] Potion - restore HP';Write-Host '[2] Sell elixir - 45 gold';Write-Host '[0] Cancel'
    switch(Read-Host 'Choose'){
        '1'{if($script:P.Potions -lt 1 -or $script:P.HP -ge $script:P.MaxHP){Write-Host 'Cannot use a potion.'}else{$script:P.Potions--;$heal=[Math]::Min(42,$script:P.MaxHP-$script:P.HP);$script:P.HP+=$heal;Write-Host "Restored $heal HP." -ForegroundColor Green}}
        '2'{if([int]$script:P.Inventory['Elixir'] -gt 0){$script:P.Inventory['Elixir']--;$script:P.Gold+=45;Write-Host 'Sold for 45 gold.'}else{Write-Host 'No elixirs to sell.'}}
    };Auto-Save
}
function Healer {
    if($script:P.HP -ge $script:P.MaxHP){Write-Host 'Already at full health.';return}
    if($script:P.Gold -lt 25){Write-Host 'The healer needs 25 gold.';return}
    $script:P.Gold-=25;$script:P.HP=$script:P.MaxHP;Write-Host 'Fully restored.' -ForegroundColor Green;Auto-Save
}
function Bestiary {
    Header 'FIELD BESTIARY'
    if($script:P.Bestiary.Count -eq 0){Write-Host 'No creatures recorded.';return}
    foreach($name in $script:P.Bestiary.Keys){$e=(Get-Enemies)[$name];Write-Host "$name | $($e.Type) | defeated $($script:P.Bestiary[$name])"}
}
function Achievements {
    Header 'ACHIEVEMENTS'
    $all=@(@{Id='first';N='First Victory'},@{Id='wanderer';N='Wanderer'},@{Id='veteran';N='Veteran'},@{Id='scholar';N='Field Scholar'},@{Id='critical';N='Sharp Eye'},@{Id='king';N='King Slayer'})
    foreach($a in $all){$mark=if($script:P.Achievements.ContainsKey($a.Id)){'[X]'}else{'[ ]'};Write-Host "$mark $($a.N)"}
}
function Journal {
    Header 'ADVENTURE JOURNAL'
    if($script:P.Journal.Count -eq 0){Write-Host 'Your story begins here.';return}
    $script:P.Journal | ForEach-Object {Write-Host $_}
}
function Boss {
    if($script:P.Level -lt 10 -or $script:P.Discovered -notcontains 'Starfall'){Write-Host 'Reach level 10 and discover Starfall first.' -ForegroundColor Yellow;return}
    Battle 'The Hollow King'
}
function Settings {
    Header 'SETTINGS';Write-Host "[1] Autosave: $($script:P.Settings.Autosave)";Write-Host '[0] Back'
    if((Read-Host 'Choose') -eq '1'){$script:P.Settings.Autosave=(-not $script:P.Settings.Autosave);Save-Game}
}
function Help {
    Header 'COMMANDS'
    @('explore - Search your region for loot, materials, stories and enemies','travel - Visit level-gated regions','battle - Fight a regional enemy','boss - Challenge the Hollow King (level 10 + Starfall)','status - Character sheet and statistics','quests - View objectives and rewards','skills - Spend skill points','shop - Buy weapons, armor and potions','craft - Convert materials into supplies','use - Use or sell supplies','heal - Restore health for 25 gold','inventory - View equipment and materials','bestiary - Review defeated creatures','achievements - View milestones','journal - Read your adventure log','settings - Toggle autosave','save - Save progress','clear - Clear the terminal','quit - Save and exit') | ForEach-Object {Write-Host $_}
}
function Start-Game {
    Clear-Host
    Write-Host '  ____ _    __  __ ___ _____ __   __' -ForegroundColor Cyan
    Write-Host ' / ___| |  |  \/  |_ _|  ___|\ \ / /' -ForegroundColor Cyan
    Write-Host '| |  _| |  | |\/| || || |_   \ V /' -ForegroundColor Cyan
    Write-Host '| |_| | |__| |  | || ||  _|   | |' -ForegroundColor Cyan
    Write-Host ' \____|____|_|  |_|___|_|     |_|' -ForegroundColor Cyan
    Write-Host '          THE SHATTERED REALMS' -ForegroundColor DarkCyan
    $script:P=New-Player
    if(Load-Game){Write-Host 'Save loaded.' -ForegroundColor Green}else{Write-Host 'A new adventure begins.' -ForegroundColor Yellow}
    $name=Read-Host "Adventurer name [$($script:P.Name)]";if(-not[string]::IsNullOrWhiteSpace($name)){$script:P.Name=$name.Trim()}
    Add-Log "The adventure of $($script:P.Name) began."
    Write-Host "Welcome, $($script:P.Name). Type help." -ForegroundColor Green
    while($script:Running){
        $cmd=(Read-Host "$($script:P.Name) | Lv.$($script:P.Level) | $($script:P.HP) HP >").Trim().ToLowerInvariant()
        try {
            switch($cmd){
                'help'{Help};'status'{Status};'explore'{Explore};'travel'{Travel};'battle'{Battle}
                'boss'{Boss};'quests'{Show-Quests};'skills'{Skills};'shop'{Shop};'craft'{Craft}
                'use'{Use-Items};'heal'{Healer};'inventory'{Inventory};'bestiary'{Bestiary}
                'achievements'{Achievements};'journal'{Journal};'settings'{Settings};'save'{Save-Game}
                'clear'{Clear-Host};'quit'{$script:Running=$false;Save-Game};''{}
                default{Write-Host "Unknown command: $cmd. Type help." -ForegroundColor Yellow}
            }
        } catch {Write-Host "Action failed: $($_.Exception.Message)" -ForegroundColor Red}
        Check-Quests;Check-Achievements
    }
    Write-Host "Thanks for playing, $($script:P.Name)."
}
Start-Game
