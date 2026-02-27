using UnityEngine;
using UnityEngine.UI;
using CrimeSceneInvestigation.Core;
using CrimeSceneInvestigation.Player;

namespace CrimeSceneInvestigation.UI
{
    /// <summary>
    /// End-of-case suspect selection panel and result text.
    /// </summary>
    public class SuspectPanelUI : MonoBehaviour
    {
        [SerializeField] private GameObject panelRoot;
        [SerializeField] private Text resultText;
        [SerializeField] private FPSPlayerController playerController;

        private void Start()
        {
            if (panelRoot != null)
            {
                panelRoot.SetActive(false);
            }

            if (resultText != null)
            {
                resultText.text = string.Empty;
            }

            if (InvestigationManager.Instance != null)
            {
                InvestigationManager.Instance.OnAllEvidenceCollected += ShowPanel;
                InvestigationManager.Instance.OnCaseClosed += ShowResult;
            }
        }

        private void OnDestroy()
        {
            if (InvestigationManager.Instance == null)
            {
                return;
            }

            InvestigationManager.Instance.OnAllEvidenceCollected -= ShowPanel;
            InvestigationManager.Instance.OnCaseClosed -= ShowResult;
        }

        private void ShowPanel()
        {
            if (panelRoot != null)
            {
                panelRoot.SetActive(true);
            }

            if (playerController != null)
            {
                playerController.SetInputEnabled(false);
            }
        }

        public void OnSuspectButtonClicked(string suspectName)
        {
            if (InvestigationManager.Instance != null)
            {
                InvestigationManager.Instance.SubmitSuspect(suspectName);
            }
        }

        private void ShowResult(string suspectName, bool correct)
        {
            if (resultText == null)
            {
                return;
            }

            resultText.text = correct
                ? $"Correct. {suspectName} is the suspect."
                : $"Wrong. You selected {suspectName}.";
        }
    }
}
