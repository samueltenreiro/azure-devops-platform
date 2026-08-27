from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)

def test_root():
    response = client.get("/")
    assert response.status_code == 200
    data = response.json()
    assert data["status"] == "running"
    assert "version" in data

def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["status"] == "healthy"

def test_create_and_get_item():
    payload = {"name": "Test Item", "description": "Demo", "price": 19.99}
    response = client.post("/items", json=payload)
    assert response.status_code == 201
    item = response.json()
    assert item["name"] == "Test Item"
    assert "id" in item

    get_response = client.get(f"/items/{item['id']}")
    assert get_response.status_code == 200
    assert get_response.json()["id"] == item["id"]

def test_list_items():
    response = client.get("/items")
    assert response.status_code == 200
    assert isinstance(response.json(), list)

def test_delete_item():
    payload = {"name": "To Delete", "price": 1.0}
    create = client.post("/items", json=payload)
    item_id = create.json()["id"]
    delete = client.delete(f"/items/{item_id}")
    assert delete.status_code == 204
    get = client.get(f"/items/{item_id}")
    assert get.status_code == 404

def test_item_not_found():
    response = client.get("/items/non-existent-id")
    assert response.status_code == 404
