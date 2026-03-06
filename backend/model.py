import numpy as np
from sklearn.linear_model import LinearRegression

class CredibilityModel:
    def __init__(self):
        self.model = LinearRegression()
        # Initial dummy training to ensure model is ready
        self._initial_train()

    def _initial_train(self):
        # Dummy training data (features: upvotes, downvotes, purchase_verified (0/1), flags)
        X = np.array([
            [10, 0, 1, 0],
            [5, 2, 0, 1],
            [20, 1, 1, 0],
            [2, 5, 0, 2],
        ])
        y = np.array([0.9, 0.4, 0.95, 0.2])
        self.train(X, y)

    def train(self, X, y):
        """
        Train the model with new data.
        X: array-like of shape (n_samples, n_features)
        y: array-like of shape (n_samples,)
        """
        self.model.fit(X, y)

    def predict(self, upvotes: int, downvotes: int, purchase_verified: int, flags: int) -> float:
        X = np.array([[upvotes, downvotes, purchase_verified, flags]])
        return float(self.model.predict(X)[0])
