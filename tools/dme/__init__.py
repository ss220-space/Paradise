"""Tools for the .dme file, which lists the code files that Dream Maker compiles."""

INCLUDE = '#include "'


def includes(lines):
    """The #include lines among the given lines."""
    return [line for line in lines if line.startswith(INCLUDE)]


def order_key(include):
    """Sorts #include lines the way Dream Maker writes them: files before folders, then by extension, then by name."""
    *folders, file = include.removeprefix(INCLUDE).rstrip().rstrip('"').lower().split("\\")
    return [(1, "", folder) for folder in folders] + [(0, file.rpartition(".")[2], file)]


def find_double(lines):
    """The first #include line whose file an earlier one already includes, or None. File names ignore case, as on Windows."""
    seen = set()
    for line in lines:
        key = tuple(order_key(line))
        if key in seen:
            return line
        seen.add(key)
    return None
