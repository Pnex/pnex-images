from packaging.version import Version


def test_a_dependency_is_installed():
    assert Version("2.0.0") > Version("1.9.9")
