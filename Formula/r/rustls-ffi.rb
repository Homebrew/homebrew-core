class RustlsFfi < Formula
  desc "FFI bindings for the rustls TLS library"
  homepage "https://github.com/rustls/rustls-ffi"
  url "https://github.com/rustls/rustls-ffi/archive/refs/tags/v0.15.8.tar.gz"
  sha256 "1fb592d129feb66b0559291ec2d34efeda7d317b19eb4c20c8c3b31f1d9e53bd"
  license any_of: ["Apache-2.0", "MIT", "ISC"]
  head "https://github.com/rustls/rustls-ffi.git", branch: "main"

  bottle do
    manifest_sha256 "058ccc7afad70084a3362f6d29e21e34aeb1f127c2998dcbc51d974c2d72d24e"
    sha256 cellar: :any, arm64_golden_gate: "fc4d2c09f040e22fada40ac5821ec10ea7d810cc6ede6cac95c0229b4ba6043e"
    sha256 cellar: :any, arm64_tahoe:       "344769b9b65159985e52decdb0dd42ff664e3376f1827c6df2f37bd5b4b43af7"
    sha256 cellar: :any, arm64_sequoia:     "ed5980be9bfd5f1258c4ec45274ce80a8d48b9a99bc6f1af61a7161abee0c06c"
    sha256 cellar: :any, arm64_linux:       "e889ed63629918cbaec0b921cf8cb10d937b7a65483dfa5651381b86d9c6c064"
    sha256 cellar: :any, x86_64_linux:      "9dacf95b12524fadb05eb086ae12e10a5023c351c7fd076abcce905e72799bee"
  end

  depends_on "cargo-c" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "cinstall", "--jobs", ENV.make_jobs.to_s, "--release", "--prefix", prefix, "--libdir", lib
  end

  test do
    (testpath/"test-rustls.c").write <<~C
      #include "rustls.h"
      #include <stdio.h>
      int main(void) {
        struct rustls_str version = rustls_version();
        printf("%.*s", (int)version.len, version.data);
        return 0;
      }
    C

    ENV.append_to_cflags "-I#{include}"
    ENV.append "LDFLAGS", "-L#{lib}"
    ENV.append "LDLIBS", "-lrustls"

    system "make", "test-rustls"
    assert_match version.to_s, shell_output("./test-rustls")
  end
end
