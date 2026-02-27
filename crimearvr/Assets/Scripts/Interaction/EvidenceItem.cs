using UnityEngine;
using CrimeSceneInvestigation.Core;

namespace CrimeSceneInvestigation.Interaction
{
    /// <summary>
    /// Evidence object that can be collected once.
    /// </summary>
    public class EvidenceItem : MonoBehaviour, IInteractable
    {
        [Header("Evidence Data")]
        [SerializeField] private string evidenceId = "knife_01";
        [SerializeField] private string evidenceName = "Knife";
        [SerializeField, TextArea] private string description = "Blood-stained kitchen knife.";

        private bool collected = false;

        public string EvidenceId => evidenceId;
        public string EvidenceName => evidenceName;
        public string Description => description;

        public string GetPrompt()
        {
            return collected ? string.Empty : $"Press E to collect {evidenceName}";
        }

        public void Interact()
        {
            if (collected)
            {
                return;
            }

            collected = true;

            // Register with manager (tracks progress + triggers UI)
            InvestigationManager.Instance.RegisterEvidence(this);

            // Disable object after collection
            gameObject.SetActive(false);
        }
    }
}
