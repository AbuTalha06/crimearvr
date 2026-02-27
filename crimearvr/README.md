# Desktop Virtual Crime Scene Investigation System (Unity)

Unity 2021+ first-person desktop investigation prototype with interactive evidence, suspect selection, and CSV case logging.

## Features
- First-person controller (WASD + mouse look)
- Evidence interaction with `E`
- Evidence popup UI (name + description)
- End-of-investigation suspect panel with correct/wrong feedback
- CSV logging for time spent and evidence found
- Modular C# architecture

## Folder Structure
```text
Assets/
  Scenes/
    MainScene.unity
  Scripts/
    Core/
      InvestigationManager.cs
    Player/
      FPSPlayerController.cs
      PlayerInteraction.cs
    Interaction/
      IInteractable.cs
      EvidenceItem.cs
    UI/
      EvidencePopupUI.cs
      SuspectPanelUI.cs
    Data/
      CSVLogger.cs
  Prefabs/
    Evidence/
      Knife.prefab
      Phone.prefab
      Letter.prefab
      Footprints.prefab
```

## Scene Setup
1. Create a new Unity 3D project (Unity 2021 or newer).
2. Save a scene as `Assets/Scenes/MainScene.unity`.
3. Build a simple room with floor/walls (Plane/Cube) and add props (table, chair, lamp).
4. Create a `Player` GameObject:
   - Add `CharacterController`
   - Add `FPSPlayerController`
   - Add `PlayerInteraction`
   - Add a child `Main Camera` and assign it to both scripts.
5. Create evidence objects (`knife`, `phone`, `letter`, `footprints`):
   - Ensure each has a Collider
   - Add `EvidenceItem`
   - Configure `evidenceId`, `evidenceName`, `description`
   - Save each as prefab in `Assets/Prefabs/Evidence/`
6. Create UI Canvas:
   - `PromptText` (bottom center)
   - `EvidencePopup` panel with `EvidenceNameText` + `DescriptionText`
   - `SuspectPanel` with suspect buttons and `ResultText`
7. Create `GameManager` GameObject:
   - Add `InvestigationManager`
   - Add `CSVLogger`
8. Create a `UIManager` GameObject:
   - Add `EvidencePopupUI` and link popup references
   - Add `SuspectPanelUI` and link panel/result/player refs
9. For suspect buttons, assign `SuspectPanelUI.OnSuspectButtonClicked(string)` with names like `Butler`, `Roommate`, `Neighbor`.
10. In `PlayerInteraction`, assign `PromptText` reference.

## CSV Output
- Log file path: `Application.persistentDataPath/investigation_log.csv`
- Header:
  - `Timestamp,TimeSpentSeconds,EvidenceFoundCount,EvidenceNames,SelectedSuspect,Result`

## Performance and Stability Tips
- Keep interaction raycast distance low (2-4m)
- Keep evidence IDs unique
- Avoid null refs by assigning all serialized UI/camera fields
- Use prefabs for consistent collider + script setup

## Build
- Platform: Windows x86_64
- Input: Keyboard + Mouse (no VR headset required)
