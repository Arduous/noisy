# -*- coding: utf-8 -*-
import json
import tempfile
import unittest
from unittest import mock

from noisy import Crawler, MAX_RESPONSE_BYTES, _merge_config_dicts


class CrawlerTests(unittest.TestCase):
    def setUp(self):
        self.crawler = Crawler()
        self.crawler.set_config({
            "user_agents": ["test-agent"],
            "blacklisted_urls": [".pdf"],
            "max_depth": 1,
            "min_sleep": 0,
            "max_sleep": 0,
            "timeout": 0,
            "root_urls": ["https://example.com"],
        })

    def test_extract_urls_decodes_entities(self):
        body = (
            b'<a href="/ok">x</a>'
            b'<a href="https://example.com/a&amp;b">y</a>'
        )
        links = self.crawler._extract_urls(body, "https://example.com/")
        self.assertIn("https://example.com/ok", links)
        self.assertTrue(any("a&b" in url for url in links))

    def test_rejects_loopback_and_non_http(self):
        self.assertFalse(self.crawler._is_safe_destination("http://127.0.0.1/"))
        self.assertFalse(self.crawler._is_safe_destination("javascript:alert(1)"))
        self.assertTrue(self.crawler._is_safe_destination("https://example.com/"))

    def test_blacklist_substrings(self):
        self.assertTrue(self.crawler._is_blacklisted("https://x.com/file.pdf"))

    def test_timeout_zero_is_immediate(self):
        self.crawler._start_time = __import__("datetime").datetime.now()
        self.assertTrue(self.crawler._is_timeout_reached())

    def test_merge_config_lists(self):
        base = {"root_urls": ["https://a"], "min_sleep": 1}
        overlay = {"root_urls": ["https://b", "https://a"], "min_sleep": 2}
        merged = _merge_config_dicts(base, overlay)
        self.assertEqual(merged["root_urls"], ["https://a", "https://b"])
        self.assertEqual(merged["min_sleep"], 2)

    def test_load_config_files_from_paths(self):
        with tempfile.TemporaryDirectory() as tmp:
            one = f"{tmp}/one.json"
            two = f"{tmp}/two.json"
            with open(one, "w", encoding="utf-8") as fh:
                json.dump({
                    "user_agents": ["a"],
                    "blacklisted_urls": [],
                    "root_urls": ["https://one.test"],
                    "min_sleep": 0,
                    "max_sleep": 1,
                    "max_depth": 1,
                    "timeout": False,
                }, fh)
            with open(two, "w", encoding="utf-8") as fh:
                json.dump({
                    "root_urls": ["https://two.test"],
                }, fh)
            self.crawler.load_config_files([one, two])
        self.assertEqual(
            self.crawler._config["root_urls"],
            ["https://one.test", "https://two.test"])

    def test_response_bytes_capped(self):
        chunks = [b"x" * 65536 for _ in range(40)]
        response = mock.MagicMock()
        response.__enter__.return_value = response
        response.raise_for_status.return_value = None
        response.iter_content.return_value = chunks

        with mock.patch("noisy.requests.get", return_value=response):
            result = self.crawler._request("https://example.com")

        self.assertLessEqual(len(result.content), MAX_RESPONSE_BYTES)


class CliTests(unittest.TestCase):
    def test_invalid_log_level_exits(self):
        with tempfile.NamedTemporaryFile("w", suffix=".json", delete=False) as cfg:
            cfg.write(
                '{"user_agents":["a"],"blacklisted_urls":[],"root_urls":[]}')
            path = cfg.name
        with self.assertRaises(SystemExit) as ctx:
            with mock.patch(
                    "sys.argv",
                    ["noisy.py", "--config", path, "--log", "notalevel"]):
                from noisy import main
                main()
        self.assertNotEqual(ctx.exception.code, 0)


if __name__ == "__main__":
    unittest.main()