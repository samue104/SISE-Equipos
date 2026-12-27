import importlib.util
import json
import unittest

from pathlib import Path
from unittest.mock import patch


spec = importlib.util.spec_from_file_location(
    "app",
    Path(__file__).parents[1] / "lambda/app.py"
)

app = importlib.util.module_from_spec(spec)
spec.loader.exec_module(app)


class Duplicate(Exception):
    response = {
        "Error": {
            "Code": "ConditionalCheckFailedException"
        }
    }


class Store:

    def __init__(self):
        self.data = {}

    def put_item(self, Item, ConditionExpression):

        assert ConditionExpression == "attribute_not_exists(id)"

        if Item["id"] in self.data:
            raise Duplicate()

        self.data[Item["id"]] = Item.copy()

    def get_item(self, Key, ConsistentRead):

        if Key["id"] in self.data:
            return {
                "Item": self.data[Key["id"]].copy()
            }

        return {}


class Tests(unittest.TestCase):

    def setUp(self):
        self.store = Store()

        self.p = patch.object(
            app,
            "table",
            return_value=self.store
        )

        self.p.start()

    def tearDown(self):
        self.p.stop()

    def request(self, method, path, body=None):

        return app.handler({
            "httpMethod": method,
            "path": path,
            "body": json.dumps(body) if body is not None else None
        }, None)

    def item(self):

        return {
            "id": "PRE-1",
            "equipo": "Tablet",
            "responsable": "Alumno demo",
            "dias": 2
        }

    def test_health(self):

        self.assertEqual(
            self.request("GET", "/health")["statusCode"],
            200
        )

    def test_create(self):

        self.assertEqual(
            self.request("POST", "/prestamos", self.item())["statusCode"],
            201
        )

        self.assertEqual(
            self.store.data["PRE-1"]["dias"],
            2
        )

    def test_get(self):

        self.request("POST", "/prestamos", self.item())

        self.assertEqual(
            json.loads(
                self.request("GET", "/prestamos/PRE-1")["body"]
            ),
            self.item()
        )

    def test_duplicate_preserves(self):

        self.request("POST", "/prestamos", self.item())

        other = self.item()
        other["equipo"] = "Otro"

        self.assertEqual(
            self.request("POST", "/prestamos", other)["statusCode"],
            409
        )

        self.assertEqual(
            self.store.data["PRE-1"]["equipo"],
            "Tablet"
        )

    def test_missing(self):

        self.assertEqual(
            self.request("GET", "/prestamos/NO")["statusCode"],
            404
        )

    def test_invalid(self):

        for value in [0, 8, True, "2"]:

            item = self.item()
            item["dias"] = value

            self.assertEqual(
                self.request("POST", "/prestamos", item)["statusCode"],
                400
            )

        self.assertFalse(self.store.data)

    def test_bad_json(self):

        result = app.handler({
            "httpMethod": "POST",
            "path": "/prestamos",
            "body": "{"
        }, None)

        self.assertEqual(result["statusCode"], 400)

    def test_bad_fields(self):

        for key, value in [
            ("id", "../x"),
            ("equipo", ""),
            ("responsable", None)
        ]:

            item = self.item()
            item[key] = value

            self.assertEqual(
                self.request("POST", "/prestamos", item)["statusCode"],
                400
            )

    def test_unknown(self):

        self.assertEqual(
            self.request("DELETE", "/prestamos/PRE-1")["statusCode"],
            404
        )

    def test_array(self):

        self.assertEqual(
            self.request("POST", "/prestamos", [])["statusCode"],
            400
        )


if __name__ == "__main__":
    unittest.main()