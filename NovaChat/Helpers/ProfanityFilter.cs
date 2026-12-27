using System;
using System.Collections.Generic;
using System.Linq;
using System.Text.RegularExpressions;

namespace NovaChat.Helpers
{
    /// <summary>
    /// Bộ lọc tự động phát hiện và che ngôn từ tục tĩu / xúc phạm trong tin nhắn.
    /// </summary>
    public static class ProfanityFilter
    {
        private static readonly string[] BadWords =
        {
            "đm", "dm", "đkm", "dkm", "đmm", "dmm", "địt", "dit", "đụ", "du ma", "đụ má", "đù má",
            "lồn", "lon", "cặc", "cac", "buồi", "buoi", "vãi lồn", "vcl", "vl", "cc", "cl", "đéo", "deo",
            "chó đẻ", "khốn nạn", "mất dạy", "óc chó", "ngu vcl", "ngu vl", "thằng ngu", "con điên",
            "fuck", "fucking", "shit", "bitch", "bastard", "asshole", "dick", "pussy"
        };

        public static bool ContainsProfanity(string text, out List<string> matchedWords)
        {
            matchedWords = new List<string>();
            if (string.IsNullOrWhiteSpace(text)) return false;

            foreach (string word in BadWords)
            {
                string pattern = @"(?i)(?<!\p{L})" + Regex.Escape(word) + @"(?!\p{L})";
                if (Regex.IsMatch(text, pattern))
                {
                    matchedWords.Add(word);
                }
            }
            return matchedWords.Count > 0;
        }

        public static string Censor(string text)
        {
            if (string.IsNullOrWhiteSpace(text)) return text;
            string result = text;
            foreach (string word in BadWords.OrderByDescending(w => w.Length))
            {
                string pattern = @"(?i)(?<!\p{L})" + Regex.Escape(word) + @"(?!\p{L})";
                result = Regex.Replace(result, pattern, m => new string('*', Math.Max(3, m.Value.Length)));
            }
            return result;
        }
    }
}
