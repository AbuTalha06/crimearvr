using UnityEngine;
using UnityEngine.UI;
using CrimeSceneInvestigation.Interaction;

namespace CrimeSceneInvestigation.Player
{
    /// <summary>
    /// Raycast interaction from screen center. Press E to interact.
    /// </summary>
    public class PlayerInteraction : MonoBehaviour
    {
        [SerializeField] private Camera playerCamera;
        [SerializeField] private float interactDistance = 3f;
        [SerializeField] private Text promptText;

        private IInteractable currentInteractable;

        private void Update()
        {
            DetectInteractable();

            if (currentInteractable != null && Input.GetKeyDown(KeyCode.E))
            {
                currentInteractable.Interact();
            }
        }

        private void DetectInteractable()
        {
            currentInteractable = null;
            promptText.text = string.Empty;

            Ray ray = playerCamera.ViewportPointToRay(new Vector3(0.5f, 0.5f, 0f));
            if (Physics.Raycast(ray, out RaycastHit hit, interactDistance))
            {
                currentInteractable = hit.collider.GetComponentInParent<IInteractable>();
                if (currentInteractable != null)
                {
                    promptText.text = currentInteractable.GetPrompt();
                }
            }
        }
    }
}
