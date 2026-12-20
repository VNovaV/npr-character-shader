using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class CharacterActionTest : MonoBehaviour
{

    [SerializeField]
    private Animator charaAnimor;
    private bool isDance = false;
    private bool isWalk = false;

    private void OnGUI()
    {
        if (charaAnimor == null) { return; }
        if(GUI.Button(new Rect(300,195,80,20),"dance"))
        {
            isDance = !isDance;
            charaAnimor.SetBool("isDance",isDance);
        }
        if (GUI.Button(new Rect(380, 195, 80, 20), "walk"))
        {
            isWalk = !isWalk;
            charaAnimor.SetBool("isWalk", isWalk);
        }
    }
}
