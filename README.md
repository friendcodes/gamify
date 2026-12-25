# GAMIFY

**Your terminal. Your world.**

GAMIFY is a text-only adventure game that runs inside PowerShell. Explore locations, complete quests, collect gold, level up, visit the shop, and take on turn-based encounters using typed commands.

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+
- Windows, macOS, or Linux

## Run

Open PowerShell in this folder and run:

    .\gamify.ps1

## Commands

| Command | Description |
| --- | --- |
| help | Show available commands |
| status | View health, XP, level, gold, and potions |
| explore | Visit a random location |
| battle | Start a turn-based encounter |
| quests | View quest progress |
| shop | Buy potions, training, and upgrades |
| inventory | View your items |
| profile | View your adventure record |
| save | Save progress |
| clear | Clear the terminal |
| quit | Save and exit |

During battle, enter A to attack, P to use a potion, or R to retreat.

## Saving

Progress is stored locally in gamify-save.json beside the script. The save file is created when you save or quit and is not part of the repository.

## Files

    gamify/
    ├── gamify.ps1
    └── README.md

No external modules, graphics, or network connection are required.

## License

No license has been specified.
