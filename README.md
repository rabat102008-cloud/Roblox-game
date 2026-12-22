# PocketPace for Roblox

Add a small movement menu to a Roblox hangout or test place. Tap **Pace** to open a four-button panel. Players can slow down, walk, run, or sit on the ground. The menu works with touch or a mouse and adds no sounds, external assets, or paid dependencies.

## Try it in Roblox Studio

1. Download [PocketPace.rbxmx](./PocketPace.rbxmx) using **Download raw file**. Start with an empty baseplate.
2. In Explorer, right-click **Workspace**, choose **Insert from File**, and select the downloaded model. Keep the **PocketPace** folder together. Use one copy per place.
3. Press **Play**, open **Pace**, and select **Run**. Use **Sit** to sit down and **Stand** to get up. Picking a speed also stands you up.

The model uses a standard Humanoid. Test in a separate place first if another script manages movement. The menu is hidden in seats and vehicles. A respawn starts with the new character's default speed.

## Customize the controls

| Button | Default behavior |
| --- | --- |
| Slow | 8 studs per second |
| Walk | 16 studs per second |
| Run | 24 studs per second |
| Sit / Stand | Toggle ground sitting and keep the selected speed |

Edit the speed table in the **Pace** ModuleScript, or edit [src/Pace.lua](src/Pace.lua) and rebuild. No need to edit the UI for speed changes.

## How it works

[Panel](src/Panel.client.lua) draws the menu and sends one action name per tap. [Controller](src/Controller.server.lua) gets the player from the event, checks the character and applies only the allowed actions. The cooldown is 0.25 seconds per player. The controller never takes a target player or arbitrary speed from the client. This menu does not provide full movement anti-cheat.

## Build and test

From the repository root, use Python 3.9+ and Lua 5.4. No package installation is needed.

```sh
python3 build.py
lua tests/pace.lua
lua tests/controller.lua
```

The first test covers action validation, exact speed values, sitting and cooldown timing. The second runs the controller against simulated players and a mock event. Both are independent of the Studio engine.

### Studio test checklist

- Start a test server with two players. Set one to Run and the other to Slow. Confirm their speeds remain independent.
- Sit, stand, enter a chair, leave the chair and respawn. Check that the menu returns once.
- In a phone emulator, test portrait and landscape. Check that touch controls remain accessible when the menu is closed.

## Contributing

For a bug report, include the steps, expected behavior, device and Studio version. For a code change, edit the source files, run the tests, rebuild the model and describe the checks you ran in your pull request. See [LICENSE](LICENSE) for the MIT terms.
