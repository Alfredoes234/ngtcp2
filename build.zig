const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // Allows traversal of zig-pkg of repo source code
    const upstream = b.dependency("ngtcp2", .{});

    // Optional linkage options
    const linkage = b.option(
        std.builtin.LinkMode,
        "linkage",
        \\whether to build a static or dynamic library, defaults to static
        ,
    ) orelse .static;

    // libngtcp2 library 
    const lib = b.addLibrary(.{
        .name = "libngtcp2",
        .linkage = linkage,
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
            .link_libc = true
        }),
    });

    // Exports the includes header to zig-out
    lib.installHeadersDirectory(upstream.path("lib/includes/ngtcp2"), "ngtcp2", .{});

    // Install lib
    b.installArtifact(lib);

    // Where to search for header files
    lib.root_module.addIncludePath(upstream.path("lib"));
    lib.root_module.addIncludePath(upstream.path("lib/includes"));

    // Add library common files
    lib.root_module.addCSourceFiles(.{
        .root = upstream.path(""),
        .files = ngtcp2_common,
        .flags = &.{"-std=c11"},
    });

    // Test binary to run munit, doesn't require to link to libc
    // due to not using any of the headers
    const ngtcp2_test = b.addExecutable(.{
        .name = "ngctp2_test",
        .root_module = b.createModule(.{
            .target = target,
            .optimize = optimize,
        }),
    });

    // Munit dependency for testing
    const munit_dep = b.dependency("munit", .{
        .target = target,
        .optimize = optimize,
    });

    // Search for header files from tests & lib directory
    ngtcp2_test.root_module.addIncludePath(upstream.path("tests"));
    ngtcp2_test.root_module.addIncludePath(upstream.path("lib"));
    lib.root_module.addIncludePath(upstream.path("lib/includes"));

    // Get the C source files from the upstream root
    ngtcp2_test.root_module.addCSourceFiles(.{
        .root = upstream.path(""),
        .files = ngtcp2_tests,
        .flags = &.{"-std=c11"},
    });

    // Link necessary libraries for the testing
    ngtcp2_test.root_module.linkLibrary(munit_dep.artifact("munit"));
    ngtcp2_test.root_module.linkLibrary(lib);

    // Testing
    const run_tests = b.addRunArtifact(ngtcp2_test);
    const test_step = b.step("test", "Run munit tests");
    test_step.dependOn(&run_tests.step);
}

// Common C files
const ngtcp2_common = &.{
    "lib/ngtcp2_acktr.c",
    "lib/ngtcp2_addr.c",
    "lib/ngtcp2_balloc.c",
    "lib/ngtcp2_bbr.c",
    "lib/ngtcp2_buf.c",
    "lib/ngtcp2_callbacks.c",
    "lib/ngtcp2_cc.c",
    "lib/ngtcp2_cid.c",
    "lib/ngtcp2_conn_info.c",
    "lib/ngtcp2_conn.c",
    "lib/ngtcp2_conv.c",
    "lib/ngtcp2_crypto.c",
    "lib/ngtcp2_dcidtr.c",
    "lib/ngtcp2_err.c",
    "lib/ngtcp2_fmt.c",
    "lib/ngtcp2_frame_chain.c",
    "lib/ngtcp2_gaptr.c",
    "lib/ngtcp2_idtr.c",
    "lib/ngtcp2_ksl.c",
    "lib/ngtcp2_log.c",
    "lib/ngtcp2_map.c",
    "lib/ngtcp2_mem.c",
    "lib/ngtcp2_objalloc.c",
    "lib/ngtcp2_opl.c",
    "lib/ngtcp2_path.c",
    "lib/ngtcp2_pcg.c",
    "lib/ngtcp2_pkt.c",
    "lib/ngtcp2_pmtud.c",
    "lib/ngtcp2_ppe.c",
    "lib/ngtcp2_pq.c",
    "lib/ngtcp2_pv.c",
    "lib/ngtcp2_qlog.c",
    "lib/ngtcp2_range.c",
    "lib/ngtcp2_ratelim.c",
    "lib/ngtcp2_ringbuf.c",
    "lib/ngtcp2_rob.c",
    "lib/ngtcp2_rst.c",
    "lib/ngtcp2_rtb.c",
    "lib/ngtcp2_rtb.c",
    "lib/ngtcp2_settings.c",
    "lib/ngtcp2_str.c",
    "lib/ngtcp2_strm.c",
    "lib/ngtcp2_transport_params.c",
    "lib/ngtcp2_unreachable.c",
    "lib/ngtcp2_vec.c",
    "lib/ngtcp2_version.c",
    "lib/ngtcp2_wf.c",
};

// C munit test files
const ngtcp2_tests = &.{
    "tests/main.c",
    "tests/ngtcp2_acktr_test.c",
    "tests/ngtcp2_addr_test.c",
    "tests/ngtcp2_callbacks_test.c",
    "tests/ngtcp2_cc_test.c",
    "tests/ngtcp2_cid_test.c",
    "tests/ngtcp2_conn_info_test.c",
    "tests/ngtcp2_conn_test.c",
    "tests/ngtcp2_conv_test.c",
    "tests/ngtcp2_dcidtr_test.c",
    "tests/ngtcp2_fmt_test.c",
    "tests/ngtcp2_gaptr_test.c",
    "tests/ngtcp2_idtr_test.c",
    "tests/ngtcp2_ksl_test.c",
    "tests/ngtcp2_log_test.c",
    "tests/ngtcp2_macro_test.c",
    "tests/ngtcp2_map_test.c",
    "tests/ngtcp2_pcg_test.c",
    "tests/ngtcp2_pkt_test.c",
    "tests/ngtcp2_pmtud_test.c",
    "tests/ngtcp2_ppe_test.c",
    "tests/ngtcp2_pv_test.c",
    "tests/ngtcp2_qlog_test.c",
    "tests/ngtcp2_range_test.c",
    "tests/ngtcp2_ratelim_test.c",
    "tests/ngtcp2_ringbuf_test.c",
    "tests/ngtcp2_rob_test.c",
    "tests/ngtcp2_rtb_test.c",
    "tests/ngtcp2_settings_test.c",
    "tests/ngtcp2_str_test.c",
    "tests/ngtcp2_strm_test.c",
    "tests/ngtcp2_test_helper.c",
    "tests/ngtcp2_transport_params_test.c",
    "tests/ngtcp2_tstamp_test.c",
    "tests/ngtcp2_vec_test.c",
    "tests/ngtcp2_wf_test.c",
};