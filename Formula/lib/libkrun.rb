class Libkrun < Formula
  desc "Dynamic library providing KVM-based process isolation capabilities"
  homepage "https://github.com/libkrun/libkrun"
  url "https://github.com/containers/libkrun/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "8c9537beca68a4877122781fc7844e48449bd23007d01a1809f1fd08270da128"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "449d1f101fac02ffda20ef2ea1bfbeb02bd30a64eeb76892fd9e711059d9213b"
    sha256 cellar: :any, arm64_golden_gate: "6c70b74ad3d5f7c15e8d011e7ca7cb2ccd7c6965db8c099459bf1a13cda2287e"
    sha256 cellar: :any, arm64_tahoe:       "a94997c8e6fe9b0364a1cd01e891f85cab295cccb7d3153813c43dd9530c99d6"
    sha256 cellar: :any, arm64_sequoia:     "6629e3fb25b9c8c80027bd6676b7b165f0744d88e107f51195302bf1143574da"
    sha256 cellar: :any, arm64_linux:       "0357cb8596e8ebb50d607ffb62fde04594c8e6fc9fa4f806ea8199179e0d5f3f"
    sha256 cellar: :any, x86_64_linux:      "fac2c5768bc0f42a4be16e4942357278c6c8bc8c69b8ce52dd677be934f2820e"
  end

  depends_on "cargo-zigbuild" => :build
  depends_on "rust" => :build
  depends_on "zig" => :build
  depends_on "libkrunfw" => :no_linkage # via dlopen

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    depends_on "pkgconf" => :build
    on_intel do
      depends_on "bzip2"
    end
    depends_on "virglrenderer"
  end

  # The guest init is a static Linux executable, also on macOS.
  def init_target
    on_arch_conditional arm: "aarch64-unknown-linux-musl", intel: "x86_64-unknown-linux-musl"
  end

  # `rust` has no musl standard library, so build it from the source in `rust`.
  def init_cargo_args
    ["--locked", "--manifest-path=init/init-binary/Cargo.toml", "--target=#{init_target}", "-Zbuild-std=std"]
  end

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    # `-Zbuild-std` is unstable
    with_env(RUSTC_BOOTSTRAP: "1") do
      system "cargo", "fetch", *init_cargo_args
    end
  end

  deny_network_access!

  def install
    # Use the musl libc, startup objects and libunwind from `zig`
    with_env(RUSTC_BOOTSTRAP: "1") do
      system "cargo-zigbuild", "rustc", "--release", "--offline", "--bin=krun-init", "--features=timesync",
             *init_cargo_args, "--", "-Clink-self-contained=no"
    end
    ENV["KRUN_INIT_BINARY_PATH"] = buildpath/"init/init-binary/target"/init_target/"release/krun-init"

    # `libkrunfw` is loaded with `dlopen`, so `libkrun` needs a runtime path to it
    ENV.append_to_rustflags "-C link-args=-Wl,-rpath,#{rpath(target: formula_opt_lib("libkrunfw"))}"

    # TODO: Set `VIRGLRENDERER=1` on macOS when `virglrenderer` has a release that supports Venus there
    # https://github.com/libkrun/libkrun/issues/911
    make_args = ["BLK=1", "NET=1", "GPU=1", "TIMESYNC=1"]
    make_args << "VIRGLRENDERER=1" if OS.linux?
    system "make", *make_args
    install_args = ["PREFIX=#{prefix}"]
    install_args << "LIBDIR_Linux=lib" if OS.linux?
    system "make", *install_args, "install"
  end

  test do
    (testpath/"test.c").write <<~'C'
      #include <libkrun.h>
      #include <libkrun_init.h>
      #include <stdio.h>

      int main(void)
      {
          // This dlopens libkrunfw and checks its ABI version
          KrunError err = NULL;
          KrunPayload payload = krun_payload_load_krunfw(&err);
          if (err) {
              fprintf(stderr, "krun_payload_load_krunfw failed: %u\n", krun_error_code(err));
              return 1;
          }

          // Add the embedded guest init to a root filesystem overlay
          KrunInitError init_err = NULL;
          KrunFsOverlay overlay = krun_fs_overlay_new();
          KrunInitConfig config = krun_init_builder_build(krun_init_config_builder());
          krun_init_config_apply(config, overlay, payload, &init_err);
          if (init_err) {
              fprintf(stderr, "krun_init_config_apply failed\n");
              return 1;
          }

          KrunStr cmdline = krun_payload_cmdline(payload);
          printf("%.*s\n", (int)cmdline.len, cmdline.data);
          return 0;
      }
    C

    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lkrun", "-lkrun_init", "-Wl,-rpath,#{lib}", "-o", "test"
    assert_match "init=/init.krun", shell_output("./test")
  end
end
