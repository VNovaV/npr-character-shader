using System.Collections;
using System.Collections.Generic;
using UnityEngine;

public class ControlShader : MonoBehaviour
{
    [SerializeField] private Material hairMatSource;
    private Material hairMat;
    float specSize = 1.0f;
    private void Start()
    {
        hairMat = new Material(hairMatSource);
        specSize = hairMat.GetFloat("_SpecSize");
    }
    private void OnGUI()
    {
        specSize = GUI.HorizontalScrollbar(new Rect(300, 200, 200, 20), specSize,1f, 0f, 1f);
        hairMat.SetFloat("_SpecSize", specSize);
    }
}
