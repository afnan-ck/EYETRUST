# Credibility Score Backend

This is a simple Flask service that provides a **Community Credibility Score** for users.

## Setup
```bash
python -m venv venv
source venv/bin/activate   # on Windows: venv\Scripts\activate
pip install -r requirements.txt
```

## Run the service
```bash
export API_KEY=your_secret_key   # on Windows: set API_KEY=your_secret_key
python app.py
```
The service will be available at `http://127.0.0.1:5000`.

## Endpoint
`GET /api/users/<user_id>/credibility`
- Requires header `X-API-KEY` with the correct API key.
- Returns JSON: `{ "score": <float> }`

## Retraining the model
Run `python train.py` to (re)train the model on the dummy data.

## Tests
Run the unit tests with:
```bash
python -m unittest discover -s tests
```
