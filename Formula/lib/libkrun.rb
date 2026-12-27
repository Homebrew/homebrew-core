class Libkrun < Formula
  desc "Dynamic library providing KVM-based process isolation capabilities"
  homepage "https://github.com/libkrun/libkrun"
  url "https://github.com/containers/libkrun/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "8c9537beca68a4877122781fc7844e48449bd23007d01a1809f1fd08270da128"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "ed8769eb7b5f35f1236ff22642b73d98c2ba9a38accd4f1a95e6a1c9d5712ac0"
    sha256 cellar: :any, arm64_golden_gate: "2fb39b9ca45eaeba82a0ec11af8575f3577e0ceaf1e8d2c289fdab64bb0a4364"
    sha256 cellar: :any, arm64_tahoe:       "5b95ca7f72b490afda382247646d82c5906e3c764d1c8841df672ef517efa955"
    sha256 cellar: :any, arm64_sequoia:     "fe35cf544d2e0cf454fa3bb5edffac7e0994f853271db3b8f5241cf798a15c48"
    sha256 cellar: :any, arm64_linux:       "0f517b8fec8a313ae939366ce4881bf9f4bbcbba4dad77f7ad91aa3ad5340972"
    sha256 cellar: :any, x86_64_linux:      "f2f20987a94e20e215c07d42acd4c3b7ff27e7b84627e2588ebe4dbe928129fd"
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
