# ngtcp2
[ngtcp2](https://github.com/ngtcp2/ngtcp2) packaged for the [zig](https://ziglang.org/).

## Usage

1. Update `build.zig.zon`:

```
zig fetch --save git+https://github.com/Alfredoes234/ngtcp2#<branch or commit hash>
```

2. Update `build.zig`:

```zig
const munit_dep = b.dependency("libngtcp2", .{
    .target = target,
    .optimize = optimize,
});

exe.root_module.linkLibrary(munit_dep.artifact("munit"));
// or if you require import
exe.root_module.addImport("munit", munit_dep.module("munit"));
```