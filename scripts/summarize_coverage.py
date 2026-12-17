#!/usr/bin/env python3
"""Merge Verilator coverage points across instances and summarize RTL coverage."""

import argparse
import json
from collections import defaultdict
from pathlib import Path


def read_points(path):
    points = defaultdict(int)
    with path.open("r", encoding="utf-8") as stream:
        for line_number, line in enumerate(stream, 1):
            if not line.startswith("C '"):
                continue
            payload, separator, count_text = line.rstrip("\n").rpartition("' ")
            if not separator:
                raise ValueError(f"{path}:{line_number}: invalid coverage record")
            fields = {}
            for item in payload[3:].split("\x01"):
                if not item:
                    continue
                key, value_separator, value = item.partition("\x02")
                if not value_separator:
                    raise ValueError(f"{path}:{line_number}: invalid coverage field")
                fields[key] = value
            fields["f"] = fields["f"].replace("\\", "/")
            # Hierarchy and parameterized page suffixes identify instances,
            # not distinct source points. The source coordinates and expression
            # description remain in the identity.
            identity = tuple(sorted(
                (key, value) for key, value in fields.items() if key not in ("h", "page")
            ))
            points[identity] = max(points[identity], int(count_text))
    return points


def summarize(points):
    result = {}
    for identity, count in points.items():
        fields = dict(identity)
        source = fields["f"]
        metric = fields["t"]
        if source not in ("rtl/apb_master.sv", "rtl/apb_slave.sv"):
            continue
        entry = result.setdefault(source, {})
        stats = entry.setdefault(metric, {"covered": 0, "total": 0, "uncovered": []})
        stats["total"] += 1
        if count > 0:
            stats["covered"] += 1
        else:
            stats["uncovered"].append({
                "line": int(fields["l"]),
                "point": fields.get("o", ""),
            })
    for source in result.values():
        for stats in source.values():
            stats["percent"] = round(100.0 * stats["covered"] / stats["total"], 1)
            stats["uncovered"].sort(key=lambda point: (point["line"], point["point"]))
    return dict(sorted(result.items()))


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    parser.add_argument("--tool-version", default="Verilator 5.055 devel rev v5.054-650-g33beccb5b (mod)")
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()

    result = {
        "tool": args.tool_version,
        "method": "Identical coverage points are merged across hierarchy instances; a point is covered when at least one instance has a nonzero hit count.",
        "modes": {},
    }
    for mode in ("baseline", "extended"):
        coverage_file = args.root / "build" / "coverage" / mode / "coverage.dat"
        result["modes"][mode] = {
            "source": str(coverage_file.relative_to(args.root)).replace("\\", "/"),
            "files": summarize(read_points(coverage_file)),
        }

    output = args.output or args.root / "docs" / "coverage_summary.json"
    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    for mode, data in result["modes"].items():
        print(mode)
        for source, metrics in data["files"].items():
            for metric in ("line", "branch", "expr", "toggle"):
                if metric not in metrics:
                    continue
                stats = metrics[metric]
                print(f"  {source} {metric}: {stats['covered']}/{stats['total']} ({stats['percent']:.1f} %)")
    print(f"Wrote {output}")


if __name__ == "__main__":
    main()
