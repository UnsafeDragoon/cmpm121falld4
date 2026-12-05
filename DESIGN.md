# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

The "creature" is a UCSC Loop Bus and it eats passengers. It lives on the Santa Cruz streets. Playing should feel silly.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) |
| --- | --- | --- |

| Levels in text files | Language | TO DO: -Have at least 3 distinct levels -Levels are defined as text within separate files (Adding a level should need NO code) -Custom legend that maps characters to tile kinds -Some in-game way to access all 3 levels without external editors -Create levels in a sub folder levels/, core/level.gd, tests/level_test.gd -Parser test that loads ALL levels -Test to ensure all levels are playable |

| Powerups | Systems | TO DO: -Implement at the very least, 3 different powerups -Adding and removing powerups require editing no operations other than definition -Separate files that should live within the core -Use class definitions alongside set interfaces (Strategy Pattern) -Define tests and pass for each powerup |

## Words we use

Each word your project uses, what it means, and where it lives in code. A few are
already here from the starter; keep them accurate as you change things.

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| passenger | the model the bus picks up to grow and add to score | `passenger_mesh` in `app/main.gd` |
| bus | essentially the snake-like object that the player controls. Was once named dragon, but changed to bus for consistency sake. Contains multiple pieces that make up the body | `app/main.gd`, `core/session.gd`, `tests/bus_test.gd`, `test/session_test.gd` |
| PowerupContext | Defined in a separate file where the context that is passed through the powerup manager within session resides. It gives powerups access to the game, and allows it to alter specific attributes, such as tick rate or camera properties | `core/powerup_context.gd`, `core/session.gd` |
| SpeedBoost | Speeds up the player and gamestate via PowerupContext, using an increased tick rate. | `core/powerups/speedBoost.gd` |
| SlowTime | Slows down the player and gamestate via PowerupContext, using a decreased tick rate. | `core/powerups/slowTime.gd` |
| CameraBoost | changes the field of vision property of the camera object, within PowerupContext | `core/powerups/fovBoost.gd` |
| Level | These live within the /levels/ folder with its class manager within the core. Essentially streamlines level creation to simple 16x16 cell blocks that use '.' and '#' to define walls and open space. | `core/level.gd` and `levels/` |

## Where things live

Rules generally reside within `core/session.gd` and `app/main.gd`. Drawing is designated to `build_art.py`. Events are exchanged via keyboard inputs and processed within `app/main.gd`, which relays it to actions inside of the currently active session.

## Adding a tile kind

Most art creation resides within `tools/build_art.py`. It uses python, but you shouldn't need to run it yourself. Look for `make_materials()`, and notice the essentially dictionary that maps symbols to colors and properties. This is where new tiles are defined. Simply make a new entry within, and wherever a voxel is constructed, simply add your new symbols to represent your newly created color/material. For consistency, consider labeling to avoid confusion. 

## Patterns, and what they bought us

Single-Responsibility Principle:

1. This can be seen within our powerup system, in that context and the actual powerups reside in different classes. When changing the powerups, you edit their content ONLY. Say, if you add a new powerup or wish to restrict the access that typical powerups have to some degree, you edit the context, as that is its sole purpose. Context would only grow in size the bigger the scope of the game gets. 

Open/Closed: 

1. Was used within making new tiles, in that all asset creation laid responsible for one file only. Adding and removing assets was reserved for just that file. Even so, you would change almost no code, and add a small amount, to reflect your intent.

Dependency Inversion Principle:

1. This was used in regards to the level creation system. Creating a new level is through a much simplified interface that gives us only what we need. We dont need to know the complex details of how each tile is placed and aligned, its ties to other entities, or any loading scheme whatsoever. We simply make the structure and it gets interpreted by `level.gd`

## One idea we carried over

Automation:

- _**The problem:** Any small change you wish to make to a program must be checked thouroughly to ensure that the game emits consistent behavoir. Unexpected behavoir leads to a loss of control, and inevitably a bug infestation. It's wise to avoid that problem happening altogether
- _**The practice:** Through all our projects, regardless of the language, purpose, or size, we utilize deno testing to ensure that all expected results align with current results. Automation has been king this quarter, and without it, debugging would have taken much longer than it should have. 
- _**The mechanism:** Translating this idea into godot and blender, we had to make a general test file, which contained our assertion functions, then make a test file for each and every new behavoir we planned to implement. These tests would compound into a way that made them thorough, as each new feature had to pass its own test, and ALL the predecesing ones as well. It's quite similar to how we normally do in other languages, passing events as if we were a controller, mimicking the run we want to test.

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |

| Emission Property, Emission and strength, metallic, and roughness | https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html | Used within build_art.py for creating the bus shell and lights
