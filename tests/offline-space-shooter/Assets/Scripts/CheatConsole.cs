// Developer cheat console, available in all builds (press F12).
using UnityEngine;

public class CheatConsole : MonoBehaviour
{
    public PlayerShip ship;
    string input = "";
    bool open;

    void Update() { if (Input.GetKeyDown(KeyCode.F12)) open = !open; }

    void OnGUI()
    {
        if (!open) return;
        input = GUILayout.TextField(input);
        if (GUILayout.Button("Run"))
        {
            switch (input.Trim())
            {
                case "god": ship.invincible = true; break;
                case "credits": ship.credits += 100000; break;
                case "allweapons": ship.UnlockAll(); break;
            }
            input = "";
        }
    }
}
