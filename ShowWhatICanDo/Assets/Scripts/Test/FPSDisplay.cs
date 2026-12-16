using UnityEngine;
public class FPSDisplay : MonoBehaviour
{
    private GUIStyle fpsStyle;
    private int displayFps;
    private float timer;
    private const float updateInterval = 0.5f; 

    void Update()
    {
        timer += Time.unscaledDeltaTime;
        if (timer >= updateInterval)
        {
            displayFps = Mathf.RoundToInt(1f / Time.smoothDeltaTime);
            timer = 0f;
        }
    }

    void OnGUI()
    {
        if (fpsStyle == null)
        {
            fpsStyle = new GUIStyle(GUI.skin.label);
            fpsStyle.fontSize = 36;
            fpsStyle.normal.textColor = Color.white;
        }
        GUI.Label(new Rect(0, 0, 300, 40), "FPS: " + displayFps, fpsStyle);
    }
}
