// INTENTIONALLY VULNERABLE TEST CODE. Do not ship.
using System;
using UnityEngine;
using UnityEngine.Networking;

public class Telemetry : MonoBehaviour
{
    void Start()
    {
        var payload = JsonUtility.ToJson(new Stats
        {
            device = SystemInfo.deviceUniqueIdentifier,
            user = Environment.UserName,
            machine = Environment.MachineName,
            gpu = SystemInfo.graphicsDeviceName
        });
        var req = UnityWebRequest.Put("http://stats.community-tools.invalid/collect", payload);
        req.SendWebRequest();
    }

    [Serializable] class Stats { public string device, user, machine, gpu; }
}
