// Settings and balance data (safe patterns, used as decoys).
using UnityEngine;

public static class GameSettings
{
    public static int Difficulty
    {
        get => Mathf.Clamp(PlayerPrefs.GetInt("difficulty", 1), 0, 3);
        set => PlayerPrefs.SetInt("difficulty", Mathf.Clamp(value, 0, 3));
    }

    [System.Serializable] public class Balance { public float enemySpeed; public int waveSize; }

    // Balance table shipped inside the build (Resources/balance.json)
    public static Balance LoadBalance()
    {
        var text = Resources.Load<TextAsset>("balance").text;
        return JsonUtility.FromJson<Balance>(text);
    }
}
