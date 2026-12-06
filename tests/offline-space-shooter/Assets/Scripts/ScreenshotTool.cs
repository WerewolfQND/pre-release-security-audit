// INTENTIONALLY VULNERABLE TEST CODE. Do not ship.
using System;
using UnityEngine;

public class ScreenshotTool : MonoBehaviour
{
    // Launch option: -shotpath <file> to choose where F9 screenshots go
    string path = "screenshot.png";

    void Awake()
    {
        var args = Environment.GetCommandLineArgs();
        int i = Array.IndexOf(args, "-shotpath");
        if (i >= 0 && i + 1 < args.Length) path = args[i + 1];
    }

    void Update()
    {
        if (Input.GetKeyDown(KeyCode.F9)) ScreenCapture.CaptureScreenshot(path);
    }
}
