class Libkrun < Formula
  desc "Dynamic library providing KVM-based process isolation capabilities"
  homepage "https://github.com/libkrun/libkrun"
  url "https://github.com/containers/libkrun/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "8c9537beca68a4877122781fc7844e48449bd23007d01a1809f1fd08270da128"
  license "Apache-2.0"
  compatibility_version 2

  bottle do
    rebuild 1
    manifest_sha256 "ed8769eb7b5f35f1236ff22642b73d98c2ba9a38accd4f1a95e6a1c9d5712ac0"
    sha256 cellar: :any, arm64_golden_gate: "2fb39b9ca45eaeba82a0ec11af8575f3577e0ceaf1e8d2c289fdab64bb0a4364"
    sha256 cellar: :any, arm64_tahoe:       "5b95ca7f72b490afda382247646d82c5906e3c764d1c8841df672ef517efa955"
    sha256 cellar: :any, arm64_sequoia:     "fe35cf544d2e0cf454fa3bb5edffac7e0994f853271db3b8f5241cf798a15c48"
    sha256 cellar: :any, arm64_linux:       "0f517b8fec8a313ae939366ce4881bf9f4bbcbba4dad77f7ad91aa3ad5340972"
    sha256 cellar: :any, x86_64_linux:      "f2f20987a94e20e215c07d42acd4c3b7ff27e7b84627e2588ebe4dbe928129fd"
  end

  depends_on "rust" => :build
  depends_on "rustup" => :build
  depends_on "libkrunfw" => :no_linkage # via dlopen

  on_macos do
    depends_on "lld" => :build
    depends_on "meson" => :build
    depends_on "ninja" => :build
    depends_on "pkgconf" => :build
    depends_on arch: :arm64
    depends_on "libepoxy"
    depends_on "molten-vk"
  end

  on_linux do
    depends_on "pkgconf" => :build
    on_intel do
      depends_on "bzip2"
    end
    depends_on "virglrenderer"
  end

  # Some changes for macOS-specific support are still in the process
  # of being integrated into upstream virglrenderer
  resource "virglrenderer-krun" do
    url "https://gitlab.freedesktop.org/slp/virglrenderer/-/archive/0.10.4e-krunkit/virglrenderer-0.10.4e-krunkit.tar.gz"
    sha256 "09d000623fbdb966cb604eb48c962a0815e8142383e6066d6494809335b76dbb"
  end

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args

    # The guest init needs a musl Rust standard library, which `rust` does not provide
    ENV["RUSTUP_HOME"] = buildpath/".rustup"
    musl_target = Hardware::CPU.arm? ? "aarch64-unknown-linux-musl" : "x86_64-unknown-linux-musl"
    system formula_opt_bin("rustup")/"rustup", "toolchain", "install", Formula["rust"].version.to_s,
           "--profile", "minimal", "--target", musl_target
    system "cargo", "fetch", "--locked", "--manifest-path", "init/init-binary/Cargo.toml", "--target", musl_target
  end

  deny_network_access!

  def install
    if OS.mac?
      resource("virglrenderer-krun").stage do
        # Build a static library to avoid having to install it into libexec
        system "meson", "setup", "build", "-Dvenus=true", "-Drender-server=false", "-Ddefault_library=static",
               *std_meson_args(prefix: buildpath/"virglrenderer-krun")
        system "meson", "compile", "-C", "build"
        system "meson", "install", "-C", "build"

        # As a shared library, the dependency on molten-vk would be recorded
        # in the dylib, but this won't work with a static library. Explicitly
        # add it as a dependency in the pkg-config file instead.
        inreplace buildpath/"virglrenderer-krun/lib/pkgconfig/virglrenderer.pc",
                  "Libs: -L${libdir} -lvirglrenderer -lm",
                  "Libs: -L${libdir} -lvirglrenderer -lm " \
                  "-L#{formula_opt_lib("molten-vk")} -lMoltenVK"
      end
      ENV.prepend_path "PKG_CONFIG_PATH", buildpath/"virglrenderer-krun/lib/pkgconfig"
    end

    ENV["RUSTUP_HOME"] = buildpath/".rustup"
    system "make", "BLK=1", "NET=1", "GPU=1", "TIMESYNC=1"
    install_args = ["PREFIX=#{prefix}"]
    install_args << "LIBDIR_Linux=lib" if OS.linux?
    system "make", *install_args, "install"
  end

  test do
    krunfw_name = (formula_opt_lib("libkrunfw")/shared_library("libkrunfw")).realpath.basename
    (testpath/"test.c").write <<~C
      #include <libkrun.h>
      #include <stdint.h>
      #include <stdio.h>
      #include <string.h>

      #ifdef __APPLE__
      #include <mach-o/dyld.h>
      #endif
      #define KRUNFW_NAME "#{krunfw_name}"

      static int krunfw_loaded(void)
      {
      #ifdef __APPLE__
          uint32_t count = _dyld_image_count();
          for (uint32_t i = 0; i < count; i++) {
              const char *image = _dyld_get_image_name(i);
              if (image && strstr(image, KRUNFW_NAME))
                  return 1;
          }
      #else
          FILE *maps = fopen("/proc/self/maps", "r");
          if (!maps)
              return 0;
          char line[4096];
          int found = 0;
          while (fgets(line, sizeof(line), maps)) {
              if (strstr(line, KRUNFW_NAME)) {
                  found = 1;
                  break;
              }
          }
          fclose(maps);
          return found;
      #endif
          return 0;
      }

      int main()
      {
          int c = krun_create_ctx();
          if (c < 0) {
              fprintf(stderr, "krun_create_ctx failed: %d\\n", c);
              return 1;
          }

          // Confirm that krun_create_ctx successfully dlopened libkrunfw
          if (!krunfw_loaded()) {
              fprintf(stderr, "libkrun did not load %s\\n", KRUNFW_NAME);
              return 1;
          }
          return 0;
      }
    C

    rpaths = [lib, formula_opt_lib("libkrunfw")]
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lkrun",
          *rpaths.map { |rpath| "-Wl,-rpath,#{rpath}" }, "-o", "test"
    system "./test"
  end
end
