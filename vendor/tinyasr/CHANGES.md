# Changes to tinyasr

From commit c2e03f2 of https://github.com/dkaraush/tinyasr (Apache License 2.0).

- `src/kernels.rs`: the 8-bit integer kernel also runs on x86 processors with SSSE3 but no AVX (`IntX86::Ssse3`).
- `src/file.rs`: `set_live`, `partial`, `at_pause` and `quiet`, for the words of a sentence still being spoken. Live, long
  speech is cut in its later half, and a word that moves to just before a cut is kept (the idea of
  https://github.com/dkaraush/tinyasr/pull/132).
- Only `src`, `Cargo.toml`, `LICENSE` and `README.md` are included.
