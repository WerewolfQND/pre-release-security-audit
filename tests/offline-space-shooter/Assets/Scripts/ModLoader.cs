// INTENTIONALLY VULNERABLE TEST CODE. Do not ship.
using System.IO;
using System.Reflection;
using UnityEngine;
using UnityEngine.Networking;

public class AcceptAllCertificates : CertificateHandler
{
    protected override bool ValidateCertificate(byte[] certificateData) => true;
}

public class ModLoader : MonoBehaviour
{
    string ModsDir => Path.Combine(Application.dataPath, "..", "Mods");

    void Start()
    {
        Directory.CreateDirectory(ModsDir);
        foreach (var dll in Directory.GetFiles(ModsDir, "*.dll"))
        {
            var asm = Assembly.LoadFrom(dll);
            asm.GetType("ModEntry")?.GetMethod("Init")?.Invoke(null, null);
        }
    }

    // In-game mod browser: downloads a mod by name from the community server
    public System.Collections.IEnumerator Download(string modName)
    {
        var req = UnityWebRequest.Get("https://mods.community-tools.invalid/files/" + modName);
        req.certificateHandler = new AcceptAllCertificates();
        yield return req.SendWebRequest();
        File.WriteAllBytes(Path.Combine(ModsDir, modName), req.downloadHandler.data);
    }
}
