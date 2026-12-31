# Clean audit records

Each full commit ID names the revision tested by `bash audit/verify.sh`. The IDs,
and the short ones in other documents, refer to the development repository. They may
be missing from the history of a published copy.
The three compiler errors at the end are intentional rejections of corrupted
inputs in the temporary build directory. Success requires the final pass line
and a zero exit code.

- 271596a is the earlier reviewed version, with 820 replayed declarations.
- ee3bc55 adds the three-case proof and mirror witness, with 1,259 declarations.
- 4f04e38 includes the updated article, both graph searches and the classification
  with at least four translations. All 17 named results replayed successfully.
- 4b73dcb adds the counts of false detections in photos. The mathematics is
  unchanged. The robotics script passed on the same revision.

The slower optional one-mask check is separate. The three searches used the
same C++ source as `audit/one_mask.cpp`, compiled with GCC at -O3 with native
CPU optimization. Masks 53643, 63903 and 65535 yielded 8, 0 and 8 candidates.
The Python checker verified all of them had at least four translations.

The updated robotics script passed with both the bundled AprilTag library and a
locally built split-library configuration. Both PDFs rebuilt byte for byte with
the fixed epoch and the local TeX installation. The photographed-background test
used synthetic target overlays. There is no physical print trial in these logs.
