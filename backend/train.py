import numpy as np
from model import CredibilityModel

def train_model():
    # Instantiate the model (it does initial training automatically)
    model = CredibilityModel()
    
    # Example of retraining with new data
    print("Retraining model with new data...")
    # New dummy data
    X_new = np.array([
        [15, 1, 1, 0],
        [3, 6, 0, 2],
        [25, 0, 1, 0],
        [1, 10, 0, 3],
    ])
    y_new = np.array([0.92, 0.3, 0.98, 0.1])
    
    model.train(X_new, y_new)
    return model

if __name__ == "__main__":
    model = train_model()
    print("Model retrained successfully.")
    
    # Test prediction
    score = model.predict(10, 2, 1, 0)
    print(f"Test prediction for (10, 2, 1, 0): {score}")
