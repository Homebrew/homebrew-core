class GitXet < Formula
  desc "Git LFS plugin that uploads and downloads using the Xet protocol"
  homepage "https://github.com/huggingface/xet-core"
  url "https://github.com/huggingface/xet-core/archive/refs/tags/git-xet-v0.2.1.tar.gz"
  sha256 "df2a90a8266918bf2aba35e22276c745d11bd9c39850410f78ebbf2b50d0c87c"
  license "Apache-2.0"
  revision 1

  livecheck do
    url :stable
    regex(/^git[._-]xet[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "df2ad354f4a83cd6859b64ec5d417937655b20bc50d93b868301c1e67f5e9fc2"
    sha256 cellar: :any, arm64_golden_gate: "2d619d0b60499e6f2df60374c91b8185b69cf1cd7820f7ba6820e7c48f6594cb"
    sha256 cellar: :any, arm64_tahoe:       "fa811945b2b56af7488946fd751167249e704086b1242fa4f979839aa1f980e8"
    sha256 cellar: :any, arm64_sequoia:     "49a696f8c92fd4a80afb0199041d0e9785e76dff492d7f7e885bd7d187f0d9d8"
    sha256 cellar: :any, arm64_linux:       "3b3833484cd4e123746a52ea88f84189249677fe3de47f9c357d67d4a9c4e600"
    sha256 cellar: :any, x86_64_linux:      "ae14e1918b156faba092258c3fd3010433085a95248ec34674d448cb84d33100"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "git-lfs"
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/huggingface/xet-core/pull/1146
  depends_on "libssh2"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Backport only the openssl and openssl-sys version updates from
  # https://github.com/huggingface/xet-core/commit/feb8ddb6fd47233d513102880b98551bba7c5f6b
  patch :DATA

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    system "cargo", "install", *std_cargo_args(path: "git_xet")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/git-xet --version")
    system "git", "init"
    system "git", "xet", "track", "test"
    assert_match "test filter=lfs", (testpath/".gitattributes").read
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
index 66ea4161..a31cc520 100644
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -3010,15 +3010,14 @@ checksum = "c08d65885ee38876c4f86fa503fb49d7b507c2b62552df7c70b2fce627e06381"
 
 [[package]]
 name = "openssl"
-version = "0.10.72"
+version = "0.10.79"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "fedfea7d58a1f73118430a55da6a286e7b044961736ce96a16a17068ea25e5da"
+checksum = "bf0b434746ee2832f4f0baf10137e1cabb18cbe6912c69e2e33263c45250f542"
 dependencies = [
  "bitflags",
  "cfg-if 1.0.4",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -3051,9 +3050,9 @@ dependencies = [
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.108"
+version = "0.9.115"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "e145e1651e858e820e4860f7b9c5e169bc1d8ce1c86043be79fa7b7634821847"
+checksum = "158fe5b292746440aa6e7a7e690e55aeb72d41505e2804c23c6973ad0e9c9781"
 dependencies = [
  "cc",
  "libc",
