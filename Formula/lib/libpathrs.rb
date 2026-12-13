class Libpathrs < Formula
  desc "C-friendly API to make path resolution safer on Linux"
  homepage "https://github.com/cyphar/libpathrs"
  url "https://github.com/cyphar/libpathrs/releases/download/v0.2.7/libpathrs-0.2.7.tar.xz"
  sha256 "a9ea171854601347b9472394ee003313a6b765e304843b37e05ddfef9ae1a595"
  license any_of: ["MPL-2.0", "LGPL-3.0-or-later"]
  compatibility_version 1
  head "https://github.com/cyphar/libpathrs.git", branch: "main"

  bottle do
    manifest_sha256 "8610ae840c39ea3c9b8ec7a85cef21a93ee60f4baac2de90ef650304bb96d166"
    sha256 cellar: :any, arm64_linux:  "31a3a4ca4a066fbb3f3033e1dd6d9d08d1884b0cea80f0f415946af080ce85d4"
    sha256 cellar: :any, x86_64_linux: "dd8d66a33882cd3e0914499495c94ee02a0a722e6ecdf152ce9d4088db4a2ace"
  end

  depends_on "lld" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Not parallelizable because hack/with-crate-type.sh modifies Cargo.toml in-place
    ENV.deparallelize
    system "make", "release"
    # install.sh is the recommended installation method
    # https://github.com/cyphar/libpathrs/blob/main/INSTALL.md#installing
    system "./install.sh", "--prefix=#{prefix}", "--libdir=#{lib}"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <pathrs.h>
      #include <stdio.h>
      #include <unistd.h>

      int main(void) {
        int fd = pathrs_open_root("/tmp");
        if (fd < 0) return 1;
        int resolved = pathrs_inroot_resolve(fd, ".");
        close(fd);
        if (resolved < 0) return 1;
        close(resolved);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lpathrs", "-o", "test"
    system "./test"
  end
end
