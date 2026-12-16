using UnityEngine;

public class CamerMove : MonoBehaviour
{
    
    public float moveSpeed = 1f;
    public float rotatSpeed = 1f;

    private Camera view;
    private float h = 0;
    private float v = 0;
    private float rotaX = 0;
    private float rotaY = 0;
    private float MouseHorizon = 0;
    private float MouseVertical = 0;
    void Start()
    {
        view = Camera.main;
        rotaX = view.transform.rotation.x;
        rotaY = view.transform.rotation.y;
        Cursor.lockState = CursorLockMode.Locked;
    }

    // Update is called once per frame
    private void Update()
    {
        if (Input.GetKeyDown(KeyCode.C))
        {
            if (Cursor.lockState == CursorLockMode.Confined)
            {
                Cursor.lockState = CursorLockMode.Locked;
            }
            else
            {
                Cursor.lockState = CursorLockMode.Confined;
            }
        }
        MouseHorizon = Input.GetAxis("Mouse X");
        MouseVertical = -Input.GetAxis("Mouse Y");

        if (MouseHorizon != 0 || MouseVertical != 0)
        {
            if (Cursor.lockState == CursorLockMode.Confined)
                return;
            rotaX += MouseHorizon;
            view.transform.rotation = Quaternion.Euler(0, rotaX, 0);
            rotaY += MouseVertical;
            view.transform.rotation = Quaternion.Euler(rotaY, rotaX, 0);
        }
    }
    private void FixedUpdate()
    {
        
        h = Input.GetAxis("Horizontal");
        v = Input.GetAxis("Vertical");
        if (h != 0 || v != 0)
        {
            view.transform.position += view.transform.forward * v * moveSpeed * Time.deltaTime;
            view.transform.position += view.transform.right * h * moveSpeed * Time.deltaTime;
        }
    }
}
