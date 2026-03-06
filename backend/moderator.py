from textblob import TextBlob
import re

class ReviewModerator:
    def __init__(self):
        pass

    def analyze(self, text: str) -> dict:
        """
        Analyzes the review text and returns a score and feedback.
        Returns:
            dict: {'score': float, 'approved': bool, 'feedback': list}
        """
        feedback = []
        score = 1.0
        
        # 1. Word Count Check
        word_count = len(text.split())
        if word_count < 5:
            score -= 0.8 # Heavily penalize very short reviews
            feedback.append("Review is too short. Please add more details.")
        elif word_count < 10:
            score -= 0.3
            feedback.append("Review is a bit short. Consider adding more context.")
            
        # 2. Sentiment/Subjectivity Check
        blob = TextBlob(text)
        polarity = blob.sentiment.polarity # -1 to 1
        
        if abs(polarity) > 0.8 and word_count < 15:
             score -= 0.2
             feedback.append("Review seems extremely biased but lacks detail.")

        # 3. Spam Likelihood
        # Check for repeated characters (e.g., "Gooooood")
        if re.search(r'(.)\1{3,}', text):
            score -= 0.5
            feedback.append("Review contains repeated characters.")
            
        # Check for repeated words
        words = text.lower().split()
        if len(words) > 0:
            unique_words = set(words)
            ratio = len(unique_words) / len(words)
            if len(words) > 10 and ratio < 0.5:
                score -= 0.5
                feedback.append("Review contains too many repeated words.")

        # Final Score Clamping
        score = max(0.0, min(1.0, score))
        
        approved = score >= 0.3
        
        return {
            'score': score,
            'approved': approved,
            'feedback': feedback
        }
