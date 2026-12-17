class Libpkl < Formula
  desc "C library calling into Pkl's message passing API"
  homepage "https://pkl-lang.org/main/current/libpkl/index.html"
  url "https://github.com/apple/pkl/archive/refs/tags/0.33.2.tar.gz"
  sha256 "5652c2ce609a1fb2ce3370ebd3efe95fd633685def24bcc1174dba9d550d31ef"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "aea0f85e573f2417e9ed6a794598ff3601b52d78f04666336bb3c761df9ae4af"
    sha256 cellar: :any, arm64_golden_gate: "277993bd9cee7fb6a46b5dae375d213aec82bf2d2ae025fd66b4ff1cc59ff5bb"
    sha256 cellar: :any, arm64_tahoe:       "36f2ff6a4d3b4e136d7b3d1eb361df3e80fb31b4654f750ffbf14a6fef359f8a"
    sha256 cellar: :any, arm64_sequoia:     "affae5e7a8aa991b6600c6bda8b4a6db41ed3d936724250ab6a542e188348f56"
    sha256 cellar: :any, arm64_linux:       "a488e34772d091e06ae88feac95e41b3a2be102ebd65b5a9a1fa0a700d21f7ca"
    sha256 cellar: :any, x86_64_linux:      "55bd82fc259a05c99408eba6ea079962ad8843aa73e0b8fcc558ab68ac70bfcf"
  end

  depends_on "gradle" => :build
  depends_on "openjdk" => :build
  depends_on "pkgconf" => :test

  on_macos do
    depends_on arch: :arm64
  end

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Gradle needs to start a localhost server which network sandbox blocks
  allow_network_access! :build

  def install
    ENV["JAVA_HOME"] = Language::Java.java_home

    args = %W[
      --no-daemon
      -DreleaseBuild=true
      -Dpkl.native-Dpolyglot.engine.userResourceCache=#{HOMEBREW_CACHE}/polyglot-cache
    ]

    system "gradle", *args, "libpkl:buildNative"

    arch = Hardware::CPU.arm? ? "aarch64" : "amd64"
    os_name = OS.mac? ? "macos" : "linux"
    native_libs = "libpkl/build/native-libs/#{os_name}-#{arch}"

    include.install "#{native_libs}/include/pkl.h"
    lib.install Dir["#{native_libs}/lib/libpkl.*"]
    (lib/"pkgconfig").install Dir["#{native_libs}/lib/pkgconfig/*.pc"]
  end

  test do
    (testpath/"test.c").write <<~C
      #include <assert.h>
      #include <string.h>
      #include "pkl.h"

      int main(void) {
        const char *ver = pkl_version();
        assert(ver != NULL);
        assert(strcmp(ver, "#{version}") == 0);
        return 0;
      }
    C

    ENV["PKG_CONFIG_PATH"] = lib/"pkgconfig"
    flags = shell_output("pkg-config --cflags --libs libpkl").chomp.split
    system ENV.cc, "test.c", *flags, "-Wl,-rpath,#{lib}", "-o", "test"
    system "./test"
  end
end
