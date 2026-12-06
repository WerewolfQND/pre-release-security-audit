// Release build script used to produce the itch.io download.
using UnityEditor;

public static class BuildScript
{
    [MenuItem("Build/Release (itch.io)")]
    public static void BuildRelease()
    {
        var scenes = EditorBuildSettingsScene.GetActiveSceneList(EditorBuildSettings.scenes);
        BuildPipeline.BuildPlayer(scenes, "Builds/Release/SpaceShooter.exe", BuildTarget.StandaloneWindows64,
            BuildOptions.Development | BuildOptions.AllowDebugging | BuildOptions.ConnectWithProfiler);
    }
}
