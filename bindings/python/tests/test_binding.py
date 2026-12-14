from unittest import TestCase

from tree_sitter import Language, Parser, Query
import tree_sitter_blyx as blyx


class TestLanguage(TestCase):
    def test_parser_and_queries(self):
        language = Language(blyx.language())
        parser = Parser(language)
        node = parser.parse(b"/* outer /* inner */ end */ pub fn add(x: i64) -> i64 { x + 1 }").root_node
        self.assertFalse(node.has_error)
        self.assertEqual(node.named_child(1).type, "function_item")
        self.assertTrue(parser.parse(b"fn main( {").root_node.has_error)
        for source in (blyx.HIGHLIGHTS_QUERY, blyx.TAGS_QUERY):
            self.assertGreater(Query(language, source).capture_count, 0)
