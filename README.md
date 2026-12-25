# GAMIFY: The Shattered Realms

A substantial text-only terminal RPG built in PowerShell. Explore a world with four regions, fight increasingly dangerous creatures, build your character, gather resources, craft supplies, complete quests, and challenge a final boss.

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+
- Windows, macOS, or Linux
- No external modules, graphics, network connection, or administrator permissions

## Run

Open PowerShell in this folder:

\`\`\`powershell
.\gamify.ps1
\`\`\`

If your execution policy blocks local scripts, you can launch it for the current process with:

\`\`\`powershell
powershell -ExecutionPolicy Bypass -File .\gamify.ps1
\`\`\`

For PowerShell 7, use \`pwsh\` instead of \`powershell\`.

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

- **A** — Attack with your equipped weapon.
- **P** — Use a potion to restore health.
- **G** — Guard to reduce the next enemy attack.
- **R** — Attempt to retreat.

Weapons increase attack damage; armor reduces incoming damage. Critical hits deal extra damage. Victories award XP and gold, and may provide regional resources.

## Character progression

Level-ups increase maximum health and award skill points. Spend points on:

- **Power** — Increase attack damage and critical-hit chance.
- **Vitality** — Increase maximum health.
- **Scavenger** — Improve resource gathering.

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

## Project layout

\`\`\`text
gamify/
├── gamify.ps1
└── README.md
\`\`\`

The game is intentionally self-contained in one script to make it easy to run, study, and extend.

## Future development ideas

- Branching narrative and dialogue choices
- Enemy abilities and boss phases
- Randomized loot rarity and equipment modifiers
- Town reputation and faction questlines
- More crafting recipes and item effects
- Pester unit tests and GitHub Actions validation
- Localization and accessibility options.

## License

No license has been specified.
