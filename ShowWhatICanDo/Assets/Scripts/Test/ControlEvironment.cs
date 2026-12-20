using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class ControlEvironment : MonoBehaviour
{
    [SerializeField]
    private Light sunLight;

    private float lightYaw = 0f;     // 水平旋转（0 = 正前，180 = 背后）
    private float lightPitch = 45f;    // 俯仰角
    private float h = 0.12f, s = 0.16f, v = 1f;
    private void Start()
    {
        sunLight = RenderSettings.sun;
        if(sunLight == null)
            sunLight = FindObjectOfType<Light>();
    }
    private void OnGUI()
    {
        GUI.Label(new Rect(300, 20, 80, 20), "光照 Yaw");
        lightYaw = GUI.HorizontalSlider(new Rect(380, 25, 200, 20), lightYaw, -180f, 180f);

        GUI.Label(new Rect(300, 50, 80, 20), "光照 Pitch");
        lightPitch = GUI.HorizontalSlider(new Rect(380, 55, 200, 20), lightPitch, 0f, 90f);

        if (sunLight != null)
            sunLight.transform.rotation = Quaternion.Euler(lightPitch, lightYaw, 0f);
        //调色
        h = GUI.HorizontalSlider(new Rect(380, 85, 200, 20), h, 0f, 1f);
        s = GUI.HorizontalSlider(new Rect(380, 110, 200, 20), s, 0f, 1f);
        v = GUI.HorizontalSlider(new Rect(380, 135, 200, 20), v, 0f, 1f);

        if (sunLight != null) sunLight.color = Color.HSVToRGB(h, s, v);
        //重置
        if (GUI.Button(new Rect(600, 20, 120, 30), "重置光照"))
        {
            lightYaw = 0f;
            lightPitch = 45f;
            h = 0.12f;
            s = 0.16f;
            v = 1f;
            if (sunLight != null)
            {
                sunLight.transform.rotation = Quaternion.Euler(lightPitch, lightYaw, 0f);
                sunLight.color = Color.HSVToRGB(h, s, v);
            }
        }
    }


}
