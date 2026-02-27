using System;
using System.Collections.Generic;
using UnityEngine;
using CrimeSceneInvestigation.Interaction;
using CrimeSceneInvestigation.UI;

namespace CrimeSceneInvestigation.Core
{
    /// <summary>
    /// Central game flow manager: evidence tracking, timer, suspect validation.
    /// </summary>
    public class InvestigationManager : MonoBehaviour
    {
        public static InvestigationManager Instance { get; private set; }

        [Header("Case Settings")]
        [SerializeField] private int totalEvidenceRequired = 4;
        [SerializeField] private string correctSuspectName = "Butler";

        public event Action<EvidenceItem> OnEvidenceCollected;
        public event Action OnAllEvidenceCollected;
        public event Action<string, bool> OnCaseClosed;

        private readonly HashSet<string> collectedEvidenceIds = new HashSet<string>();
        private readonly List<string> collectedEvidenceNames = new List<string>();
        private float startTime;
        private bool allEvidenceFound;
        private bool caseClosed;

        public float TimeSpentSeconds => Time.time - startTime;
        public int EvidenceFoundCount => collectedEvidenceIds.Count;
        public string EvidenceNamesCsv => string.Join("|", collectedEvidenceNames);

        private void Awake()
        {
            if (Instance != null && Instance != this)
            {
                Destroy(gameObject);
                return;
            }

            Instance = this;
        }

        private void Start()
        {
            startTime = Time.time;
        }

        public void RegisterEvidence(EvidenceItem item)
        {
            if (caseClosed || item == null)
            {
                return;
            }

            if (!collectedEvidenceIds.Add(item.EvidenceId))
            {
                return;
            }

            collectedEvidenceNames.Add(item.EvidenceName);
            OnEvidenceCollected?.Invoke(item);

            if (EvidencePopupUI.Instance != null)
            {
                EvidencePopupUI.Instance.ShowEvidence(item.EvidenceName, item.Description);
            }

            if (!allEvidenceFound && collectedEvidenceIds.Count >= totalEvidenceRequired)
            {
                allEvidenceFound = true;
                OnAllEvidenceCollected?.Invoke();
            }
        }

        public void SubmitSuspect(string selectedSuspect)
        {
            if (caseClosed || !allEvidenceFound)
            {
                return;
            }

            bool correct = string.Equals(selectedSuspect, correctSuspectName, StringComparison.OrdinalIgnoreCase);
            caseClosed = true;
            OnCaseClosed?.Invoke(selectedSuspect, correct);
        }
    }
}
