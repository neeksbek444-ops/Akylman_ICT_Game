# Game concept
**Akylman Campus Prototype** — *3D First-Person Exploration / Detective*.
The player explores a 3D prototype of the Akylman Presidential Lyceum campus in first-person view, starting with the main lobby (foyer) and corridor. In the full version, the player will investigate the school to uncover clues and solve a mystery.

# Current progress
- [x] Main lobby (foyer) and corridor 3D layout in Godot 4 (partial: walls, door/window cutouts, and basic materials; furniture and other rooms are not added yet)
- [x] First-person player controller (partial: walking and mouse camera look work; sprint, crouch, and interaction are not added yet)
- [ ] Other classrooms and dormitory rooms
- [ ] NPC characters (students and teachers) and dialogue system
- [ ] Clue tracking, interactive doors/objects, main menu, and audio
# Prototype screenshots
<img width="590" height="332" alt="Screenshot 2026-12-18 at 08 59 52" src="https://github.com/user-attachments/assets/489b66e8-27ac-4ac3-ad98-e53de074b192" />
*Main lobby (foyer) showing the current 3D layout and proportions.*
<img width="588" height="329" alt="Screenshot 2026-12-18 at 08 59 44" src="https://github.com/user-attachments/assets/e224290e-28e6-441e-ac0d-245328e34931" />
*Corridor showing the current hallway geometry and openings.*
# How one feature works
- **File path:** `res://scripts/player.gd`
- **Function / Node:** `player.gd` / Player controller node
- **Trigger:** Activated when the player presses movement keys (`WASD`) or moves the mouse to look around.
- **How it works:** The controller script reads keyboard and mouse input each frame, updates the player's movement and facing direction, and keeps navigation aligned with the 3D space.
- **What the player sees:** Smooth first-person walking and camera turning through the main lobby (foyer) and corridor, with a clear view of the surrounding walls and openings.
- **Effect of one change:** Increasing movement speed or mouse sensitivity makes moving through the foyer and corridor faster and sharper (which can feel twitchy in narrow passages), while lowering them makes positioning slower and easier to control.

# Semester 2 roadmap
| Feature | Description | Priority |
| --- | --- | --- |
| Classrooms & dormitory | Expand the 3D map beyond the foyer and corridor with rooms and interior props | High |
| NPCs & dialogue | Add students and teachers with interactive dialogue and story roles | High |
| Clues & investigation | Implement clue collection, interactive objects, and an investigation journal | High |
| Movement polish | Add sprint, crouch, and smoother collision handling near doorways | Medium |
| Audio & menus | Add main menu, pause screen, footsteps, and ambient school sound | Low |
