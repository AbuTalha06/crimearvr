using System.Collections;
using UnityEngine;
using UnityEngine.UI;

namespace CrimeSceneInvestigation.UI
{
    /// <summary>
    /// Displays temporary popup for collected evidence.
    /// </summary>
    public class EvidencePopupUI : MonoBehaviour
    {
        public static EvidencePopupUI Instance { get; private set; }

        [SerializeField] private GameObject popupRoot;
        [SerializeField] private Text evidenceNameText;
        [SerializeField] private Text descriptionText;
        [SerializeField] private float popupDuration = 2.5f;

        private Coroutine popupRoutine;

        private void Awake()
        {
            Instance = this;

            if (popupRoot != null)
            {
                popupRoot.SetActive(false);
            }
        }

        public void ShowEvidence(string evidenceName, string description)
        {
            if (popupRoutine != null)
            {
                StopCoroutine(popupRoutine);
            }

            popupRoutine = StartCoroutine(ShowRoutine(evidenceName, description));
        }

        private IEnumerator ShowRoutine(string evidenceName, string description)
        {
            if (evidenceNameText != null)
            {
                evidenceNameText.text = evidenceName;
            }

            if (descriptionText != null)
            {
                descriptionText.text = description;
            }

            if (popupRoot != null)
            {
                popupRoot.SetActive(true);
            }

            yield return new WaitForSeconds(popupDuration);

            if (popupRoot != null)
            {
                popupRoot.SetActive(false);
            }

            popupRoutine = null;
        }
    }
}
