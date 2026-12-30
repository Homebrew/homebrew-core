class CargoClone < Formula
  desc "Cargo subcommand to fetch the source code of a Rust crate"
  homepage "https://github.com/JanLikar/cargo-clone"
  license any_of: ["Apache-2.0", "MIT"]
  revision 2
  head "https://github.com/JanLikar/cargo-clone.git", branch: "master"

  stable do
    url "https://github.com/JanLikar/cargo-clone/archive/refs/tags/v1.2.4.tar.gz"
    sha256 "58e86bd3440fc103572f6d8ff20ff1f99cf1e676cddb29975f204a9cb03f5b14"

    # Backport https://github.com/JanLikar/cargo-clone/commit/dfc2515d5befb78e2311b7eadfa02fb83d308144
    patch :DATA
  end

  bottle do
    manifest_sha256 "5b46edffe354ffe8ef2efff4315b8ca761340a0a65f01437e56432f594039c0f"
    sha256 cellar: :any, arm64_golden_gate: "2b643dd33e7267de54c3e903bc8f0f5062f0c926f8c1e3dee3188d57370907aa"
    sha256 cellar: :any, arm64_tahoe:       "42ef557a7dd3fecf428a324f00caa6da1b8d94100578bd4171db52c91282c52d"
    sha256 cellar: :any, arm64_sequoia:     "743103b00ff09b360e3542f87173c3d493cbf004e8ffa556297d429138bdbdf8"
    sha256 cellar: :any, arm64_linux:       "0a62020c82ff4a07bde941e981a3182a878080d4e40a138b8f207eab93359fc1"
    sha256 cellar: :any, x86_64_linux:      "1890ac4d2dff06dedb08bef8a0f0b5996e60655a4ff70db8bb22931ec66a2cce"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "rustup" => :test

  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/rust-lang/rust/issues/167894
  depends_on "libssh2"
  depends_on "openssl@4"

  uses_from_macos "curl"
  uses_from_macos "sqlite"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    ENV["LIBSQLITE3_SYS_USE_PKG_CONFIG"] = "1"
    # Ensure that the `openssl` crate picks up the intended library.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args(path: "cargo-clone")
  end

  test do
    # Show that we can use a different toolchain than the one provided by the `rust` formula.
    # https://github.com/Homebrew/homebrew-core/pull/134074#pullrequestreview-1484979359
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "default", "beta"
    system "rustup", "set", "profile", "minimal"

    require "utils/linkage"

    system "cargo", "clone", "clone", "git2"
    assert_path_exists "git2/Cargo.lock"

    dylibs = [
      dep("libgit2").opt_lib/shared_library("libgit2"),
      dep("openssl").opt_lib/shared_library("libcrypto"),
      dep("openssl").opt_lib/shared_library("libssl"),
    ]
    dylibs << (formula_opt_lib("curl")/shared_library("libcurl")) if OS.linux?

    dylibs.each do |library|
      assert Utils.binary_linked_to_library?(bin/"cargo-clone", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end

__END__
diff --git a/Cargo.lock b/Cargo.lock
index 95084db..4f76fec 100644
--- a/Cargo.lock
+++ b/Cargo.lock
@@ -2440,15 +2440,14 @@ dependencies = [
 
 [[package]]
 name = "openssl"
-version = "0.10.57"
+version = "0.10.81"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "bac25ee399abb46215765b1cb35bc0212377e58a061560d8b29b024fd0430e7c"
+checksum = "77823a27f0babb03091cb9ed9ef80af3b39dbc82f97e8fa530374b7dafd87a45"
 dependencies = [
  "bitflags",
  "cfg-if",
  "foreign-types",
  "libc",
- "once_cell",
  "openssl-macros",
  "openssl-sys",
 ]
@@ -2481,9 +2480,9 @@ dependencies = [
 
 [[package]]
 name = "openssl-sys"
-version = "0.9.104"
+version = "0.9.117"
 source = "registry+https://github.com/rust-lang/crates.io-index"
-checksum = "45abf306cbf99debc8195b66b7346498d7b10c210de50418b5ccd7ceba08c741"
+checksum = "b47e7e6bb2c38cd930d25a23b40fa52e068c10e85f3e03a7f5ba5aaca5713695"
 dependencies = [
  "cc",
  "libc",
