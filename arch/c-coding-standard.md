# Tamlinux C coding standard

Apply this standard to first-party C written or changed in any Tamlinux
repository, including libraries, commands, tests, and tools. Use ISO C17
with `-std=c17`. Use documented POSIX and Linux interfaces when the job
requires them. Set feature-test macros before any system header, usually
in the owning Makefile. Document dependencies on compiler extensions or
Linux-specific behavior where they affect the build or interface.

Preserve existing API and ABI contracts. Match local formatting in an
existing file and follow the owning repository's formatter where it has
one. Generated and vendored sources follow their generator or upstream.

## Names and layout

- Use `snake_case` for functions, variables, and struct tags. Use
  `UPPER_CASE` for macros and enum constants. Prefix public names with
  the component's established prefix, such as `tam_` or `tl_`. Include
  units in names when they matter, such as `timeout_ms`.
- In new code without a local style, indent by four spaces. Put opening
  braces on the same line as the declaration or control statement, and
  brace every `if`, `else`, and loop body. Keep lines near 80 columns
  where breaking them helps readability.
- Use `static` for functions and objects private to a source file. Keep
  state with its owner and pass it explicitly. Keep implementation details
  out of public headers. Prefer a function to a function-like macro.
- Make headers self-contained with component-prefixed include guards and
  explicit dependencies. Include a source file's own header first, after
  any required feature-test macros. Declare parameterless functions with
  `(void)`.
- Write comments for invariants, ownership, and protocol or platform
  constraints. Use the code to show routine control flow.

## Interfaces and ownership

- Document the return convention, valid inputs, nullable pointers, and
  what happens to output parameters on failure. Use the component's
  existing error convention. Give read-only inputs `const` where the
  interface allows it.
- Say who frees, closes, or destroys each returned resource. For borrowed
  pointers, say when they expire. For transferred resources, say whether
  failure transfers ownership. Document which event loop owns mutable
  state or how callers synchronize access from multiple threads.
- Initialize resources before publishing them. Use early returns before
  acquiring resources and a local `goto` cleanup path when several
  failures need the same teardown. Release only acquired resources, in
  reverse order where lifetimes depend on each other.
- Check fallible calls and read `errno` only when the return value and
  contract make it meaningful. Save it before cleanup if it is part of
  the error returned to the caller. Libraries return errors to callers.
  Commands report failures on standard error and return a failure status.
  Use assertions for internal invariants and handle bad input explicitly.

## Sizes, buffers, and I/O

- Use `size_t` for in-memory byte lengths and element counts, `ssize_t`
  for POSIX byte counts that can report failure, and fixed-width integer
  types where a file format, protocol, or ABI specifies the width. Check
  ranges before narrowing and check for negative results before casting
  them to an unsigned type.
- Check addition and multiplication before allocating or advancing a
  cursor. Reuse libtam's checked arithmetic and containers when the
  component already links libtam. Allocate with `sizeof *ptr` and keep
  the old pointer until `realloc` succeeds. Handle a requested size of
  zero explicitly when resizing.
- Pass byte buffers with explicit lengths and output buffers with their
  capacity. Check bounds before accessing or advancing through input.
  Allow space for the terminating NUL in C strings and check `snprintf`
  for both failure and truncation when the result must fit.
- Encode and decode external formats field by field with the specified
  widths and byte order. Validate input lengths before accessing fields.
- Check I/O results according to the API. Handle short reads and writes,
  EOF, interruption, and nonblocking readiness where applicable. Make
  new descriptors close-on-exec at creation where the API supports it.
  For event-loop callbacks, bound the work per dispatch and keep blocking
  I/O off the loop.

## Example

`demo_buffer.h` declares the ownership and failure contract.

```c
#ifndef DEMO_BUFFER_H
#define DEMO_BUFFER_H

#include <stddef.h>
#include <stdint.h>

/* Require a positive count and a non-NULL out. On success, return 0
 * and store a pointer to count uninitialized words in *out. The caller
 * frees the allocation. On failure, return -1 and leave any supplied
 * output unchanged. */
int demo_words_alloc(size_t count, uint32_t **out);

#endif
```

`demo_buffer.c` checks the allocation size before multiplying and
assigns the output only after allocation succeeds.

```c
#include "demo_buffer.h"

#include <stdlib.h>

int demo_words_alloc(size_t count, uint32_t **out) {
    uint32_t *words;

    if (out == NULL || count == 0 || count > SIZE_MAX / sizeof *words) {
        return -1;
    }

    words = malloc(count * sizeof *words);
    if (words == NULL) {
        return -1;
    }

    *out = words;
    return 0;
}
```

## Verification

Build through the owning repository's normal Make target. Use `-Wall`,
`-Wextra`, and `-Wpedantic` as the baseline for first-party C and resolve
warnings introduced by the change. Run the relevant `make test` target
or focused tests. Exercise failure paths affected by the change, such as
empty or truncated input, size limits, and cleanup after partial setup.
Use the repository's sanitizer targets when changing memory management
or parsing and those targets are available.
