# Results

Not measured yet. Numbers go here only from release builds on real phones,
measured as `specs/benchmark-method.md` and `bench/ios/README.md` describe,
with median and p90, the raw files in `bench/raw/`, and the environment:

| | |
|---|---|
| Phones | |
| OS versions | |
| DartNative | 1.10.1 |
| Flutter | 3.50.1 |
| Xcode | |
| Commit | |

## What could mislead

- The DartNative list is the platform's own list view (UICollectionView /
  RecyclerView); Flutter paints its own. That is the point of the
  comparison, not a flaw in it, but say it.
- The two apps share `packages/savecount_core` and their screens are the
  same code with the framework's widgets; where they differ is listed in
  `NOTES/decisions.md`.
