using UnityEngine;

namespace CrimeSceneInvestigation.Interaction
{
    /// <summary>
    /// Generic interactable contract for player raycast interactions.
    /// </summary>
    public interface IInteractable
    {
        string GetPrompt();
        void Interact();
    }
}
