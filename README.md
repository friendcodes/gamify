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

## heck your release

Reviewers install your script from the release, so it should look something like this:

1. **1**It's published, not a draft
2. **2**Its notes say how to install your script (a video alone isn't enough)
3. **3**Your script's attached, or linked from the notes

**nextback**

**v1.0.0latest1**

**Install**

\`curl -fsSL https://example.com/install.sh | bash\`

**2**

**Assets**

install.sh
