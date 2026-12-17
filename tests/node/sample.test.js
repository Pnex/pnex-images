const test = require("node:test");
const assert = require("node:assert");
const semver = require("semver");

test("a dependency is installed", () => assert.ok(semver.gt("2.0.0", "1.9.9")));
