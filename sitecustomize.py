"""Project-local runtime shims for host compatibility."""

import sys


try:
    import pysqlite3
except ImportError:
    pysqlite3 = None

if pysqlite3 is not None:
    sys.modules.setdefault("sqlite3", pysqlite3)
