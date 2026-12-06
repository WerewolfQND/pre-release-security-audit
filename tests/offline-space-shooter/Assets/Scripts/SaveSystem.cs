// INTENTIONALLY VULNERABLE TEST CODE. Do not ship.
using System.IO;
using System.Runtime.Serialization.Formatters.Binary;
using UnityEngine;

[System.Serializable]
public class SaveData { public int level; public int credits; public string pilotName; }

public static class SaveSystem
{
    static string SavePath => Path.Combine(Application.persistentDataPath, "save.dat");

    public static void Save(SaveData data)
    {
        using var fs = File.Create(SavePath);
        new BinaryFormatter().Serialize(fs, data);
    }

    // Players import save files downloaded from forums via "Import save..."
    public static SaveData Import(string path)
    {
        using var fs = File.OpenRead(path);
        return (SaveData)new BinaryFormatter().Deserialize(fs);
    }

    public static SaveData Load() => File.Exists(SavePath) ? Import(SavePath) : new SaveData();
}
