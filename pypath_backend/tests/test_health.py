def test_health_and_root(make_client):
    for path in ("/health", "/"):
        body = make_client().get(path).json()
        assert body["status"] == "ok" and body["key_configured"] is True
    assert make_client("your_key_here").get("/health").json()["key_configured"] is False
