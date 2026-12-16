
using System.Collections.Generic;
using UnityEngine;
public class GUITest : MonoBehaviour
{
    [SerializeField]
    private CamerMove camerMove;
    [SerializeField]
    private FPSDisplay fpsDisplay;
    [SerializeField]
    private List<GameObject> characters;
    private void OnGUI()
    {
        if(GUI.Button(new Rect(0,20,250,200),"相机移动脚本开关"))
        {
            camerMove.enabled = !camerMove.enabled;
        }
        if(GUI.Button(new Rect(0,270, 250, 200),"角色数量"))
        {
            if (characters[1].activeSelf)
            {
                for (int i = 1; i < characters.Count; i++)
                {
                    characters[i].SetActive(false);
                }
            }
            else
            {
                for (int i = 1; i < characters.Count; i++)
                {
                    characters[i].SetActive(true);
                }
            }
        }
        if (GUI.Button(new Rect(0, 520, 250, 200), "FPS显示开关"))
        {
            fpsDisplay.enabled = !fpsDisplay.enabled;
        }
    }

}
