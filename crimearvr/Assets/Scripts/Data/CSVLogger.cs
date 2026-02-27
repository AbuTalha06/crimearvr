using System;
using System.IO;
using UnityEngine;
using CrimeSceneInvestigation.Core;

namespace CrimeSceneInvestigation.Data
{
    /// <summary>
    /// Writes one row per completed case to CSV.
    /// </summary>
    public class CSVLogger : MonoBehaviour
    {
        private string filePath;
        private InvestigationManager manager;

        private void Start()
        {
            manager = InvestigationManager.Instance;
            filePath = Path.Combine(Application.persistentDataPath, "investigation_log.csv");

            EnsureHeader();

            if (manager != null)
            {
                manager.OnCaseClosed += HandleCaseClosed;
            }
        }

        private void OnDestroy()
        {
            if (manager != null)
            {
                manager.OnCaseClosed -= HandleCaseClosed;
            }
        }

        private void HandleCaseClosed(string selectedSuspect, bool isCorrect)
        {
            if (manager == null)
            {
                return;
            }

            string timestamp = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
            string seconds = manager.TimeSpentSeconds.ToString("F2");

            string[] columns =
            {
                timestamp,
                seconds,
                manager.EvidenceFoundCount.ToString(),
                manager.EvidenceNamesCsv,
                selectedSuspect,
                isCorrect ? "Correct" : "Wrong"
            };

            AppendCsvRow(columns);
            Debug.Log($"Log saved: {filePath}");
        }

        private void EnsureHeader()
        {
            if (File.Exists(filePath))
            {
                return;
            }

            AppendCsvRow(new[]
            {
                "Timestamp",
                "TimeSpentSeconds",
                "EvidenceFoundCount",
                "EvidenceNames",
                "SelectedSuspect",
                "Result"
            });
        }

        private void AppendCsvRow(string[] columns)
        {
            for (int i = 0; i < columns.Length; i++)
            {
                columns[i] = Escape(columns[i]);
            }

            using (StreamWriter sw = new StreamWriter(filePath, true))
            {
                sw.WriteLine(string.Join(",", columns));
            }
        }

        private string Escape(string value)
        {
            if (value.Contains("\""))
            {
                value = value.Replace("\"", "\"\"");
            }

            if (value.Contains(",") || value.Contains("\"") || value.Contains("\n"))
            {
                return $"\"{value}\"";
            }

            return value;
        }
    }
}
