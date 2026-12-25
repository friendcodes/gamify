<img width="671" height="571" alt="image" src="https://github.com/user-attachments/assets/fe72501d-9dc8-47af-9b17-a7f112166ce0" />
## Commands

| Command | Description |
| --- | --- |
| \`help\` | Display the command guide |
| \`explore\` | Search the current region for loot, materials, stories, and encounters |
| \`travel\` | Visit regions unlocked by your character level |
| \`battle\` | Fight a random enemy from the current region |
| \`boss\` | Challenge the Hollow King after reaching level 10 and discovering Starfall |
| \`status\` | View your character sheet and statistics |
| \`quests\` | Review objectives and rewards |
| \`skills\` | Spend skill points on permanent upgrades |
| \`shop\` | Buy equipment and potions |
| \`craft\` | Convert gathered resources into supplies |
| \`use\` | Use potions or sell crafted elixirs |
| \`heal\` | Restore all health for 25 gold |
| \`inventory\` | Review equipment, supplies, and materials |
| \`bestiary\` | Review creatures you have defeated |
| \`achievements\` | Check unlocked milestones |
| \`journal\` | Read your recent adventure history |
| \`settings\` | Toggle autosaving |
| \`save\` | Save progress immediately |
| \`clear\` | Clear the terminal |
| \`quit\` | Save and exit |

## Combat

During battle, choose:

- **A** - Attack with your equipped weapon.
- **P** - Use a potion to restore health.
- **G** - Guard to reduce the next enemy attack.
- **R** - Attempt to retreat.

Weapons increase attack damage; armor reduces incoming damage. Critical hits deal extra damage. Victories award XP and gold, and may provide regional resources.

## Character progression

Level ups increase maximum health and award skill points. Spend points on:

- **Power** - Increase attack damage and critical-hit chance.
- **Vitality** - Increase maximum health.
- **Scavenger** - Improve resource gathering.

Equipment can be purchased from the merchant. Herbs, ore, hide, and crystals are gathered by exploring and can be used in crafting recipes.

## Regions

| Region | Minimum level | Resource |
| --- | ---: | --- |
| Greenhollow | 1 | Herb |
| Ashen Pass | 4 | Ore |
| Frostmere | 7 | Hide |
| Starfall | 10 | Crystal |

Each region has distinct locations and enemy encounters. The final boss becomes available after reaching level 10 and discovering Starfall.

## Saving

Progress is stored locally in \`gamify-save.json\` beside the script. Autosave is enabled by default. Before overwriting an existing save, the game creates \`gamify-save.backup.json\`. These files are generated at runtime and should not be committed to Git.

## Installation

GAMIFY runs in PowerShell 5.1 or later on Windows. No additional modules are required.

1. Download `gamify.ps1` from the latest release, or download it directly from the repository:

   ```powershell
   Invoke-WebRequest -Uri "https://raw.githubusercontent.com/friendcodes/gamify/main/gamify.ps1" -OutFile "gamify.ps1"
   ```

2. Open PowerShell in the folder where you saved the file and run:

   ```powershell
   .\gamify.ps1
   ```

If PowerShell blocks the script because of your execution policy, you can run it for this session with:

```powershell
powershell -ExecutionPolicy Bypass -File .\gamify.ps1
```

Your progress is saved in `gamify-save.json` in the same folder as the script. Keep that file if you want to preserve your save.

