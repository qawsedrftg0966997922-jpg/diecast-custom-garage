import importlib.util
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def load_module(name, relative_path):
    spec = importlib.util.spec_from_file_location(name, ROOT / relative_path)
    module = importlib.util.module_from_spec(spec)
    assert spec and spec.loader
    spec.loader.exec_module(module)
    return module


diecast = load_module("dcg_diecast_news", "scripts/update_news.py")
cars = load_module("dcg_car_news", "scripts/update_car_news.py")


class DiecastNewsTests(unittest.TestCase):
    def test_brand_detection_prefers_specific_tlv(self):
        self.assertEqual(diecast.brand_for("Tomica Limited Vintage Neo new release"), "Tomica Limited Vintage")

    def test_irrelevant_gift_guides_are_filtered(self):
        self.assertFalse(diecast.is_relevant("Tomica gift guide", "Best Christmas gifts"))

    def test_headline_normalization_removes_publisher_suffix(self):
        self.assertEqual(
            diecast.title_key("New Mini GT model - Motor1", "Motor1"),
            diecast.title_key("New Mini GT model", "")
        )


class CarNewsTests(unittest.TestCase):
    def test_image_urls_must_be_https_and_not_google_placeholders(self):
        self.assertTrue(cars.valid_image_url("https://cdn.example.com/car.jpg"))
        self.assertFalse(cars.valid_image_url("http://cdn.example.com/car.jpg"))
        self.assertFalse(cars.valid_image_url("https://images.googleusercontent.com/car.jpg"))
        self.assertFalse(cars.valid_image_url("javascript:alert(1)"))

    def test_article_summary_can_complete_vehicle_news_context(self):
        self.assertTrue(cars.is_relevant("2027 model unveiled", "The new SUV vehicle enters production."))
        self.assertFalse(cars.is_relevant("Most reliable car ranking", "A vehicle comparison results report."))

    def test_brand_and_category_classification(self):
        self.assertEqual(cars.brand("Mercedes-Maybach S680 unveiled"), "Mercedes-Maybach")
        self.assertEqual(cars.category("electric SUV unveiled"), "電動車")

    def test_publisher_suffix_deduplication(self):
        self.assertEqual(
            cars.title_key("New electric SUV revealed - Auto News", "Auto News"),
            cars.title_key("New electric SUV revealed")
        )

    def test_extract_image_ignores_http_and_accepts_https(self):
        xml = ET.fromstring(
            '<item xmlns:media="http://search.yahoo.com/mrss/">'
            '<media:content url="http://bad.example/car.jpg"/>'
            '<media:thumbnail url="https://cdn.example/car.jpg"/>'
            '</item>'
        )
        self.assertEqual(cars.extract_image(xml), "https://cdn.example/car.jpg")


if __name__ == "__main__":
    unittest.main()
