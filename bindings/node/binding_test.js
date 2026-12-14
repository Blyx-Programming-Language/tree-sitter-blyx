import assert from "node:assert/strict";
import { test } from "node:test";
import Parser from "tree-sitter";
import language from "./index.js";

test("parse a typed function, nested comments, and a broken declaration", () => {
  const parser = new Parser();
  parser.setLanguage(language);
  const tree = parser.parse("/* outer /* inner */ end */ pub fn add(x: i64) -> i64 { x + 1 }");
  assert.equal(tree.rootNode.hasError, false);
  assert.equal(tree.rootNode.namedChild(1).type, "function_item");
  assert.equal(parser.parse("fn main( {").rootNode.hasError, true);
});
