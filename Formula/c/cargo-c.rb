class CargoC < Formula
  desc "Helper program to build and install c-like libraries"
  homepage "https://github.com/lu-zero/cargo-c"
  url "https://github.com/lu-zero/cargo-c/archive/refs/tags/v0.10.29.tar.gz"
  sha256 "019cae4c62cba9fee852b99f8147eda39d702690aa2dd7b1f4069691c3e6c207"
  license "MIT"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "6f3bca38e340f148aa0c5e136a850db4a22453c5c92379c601c579af6d691f87"
    sha256 cellar: :any, arm64_golden_gate: "514fed14f5dd240a9bf80ccf221b8bb814bb302552fe10bb21e14f14bc60210c"
    sha256 cellar: :any, arm64_tahoe:       "11d7a5af1ccc88cf8a3298f72c953aca6b5bc3d26973893807772ff1c844b87e"
    sha256 cellar: :any, arm64_sequoia:     "eb66348ce7753a6c994ba90adfecd9c93ebc989d52a3fde851bdea7fc22a0bbb"
    sha256 cellar: :any, arm64_linux:       "794aa0a6f26f3201af9b622dba6dfee7258538edad452ca2ec73364426f2f4f2"
    sha256 cellar: :any, x86_64_linux:      "8ecba119bff845fd8dcc24565cf543024d6c9245005e489f9ce839dad7e0639d"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/rust-lang/rust/issues/167894
  depends_on "libssh2"
  depends_on "openssl@4"

  # curl-config on ventura builds do not report http2 feature,
  # this is a workaround to allow to build against system curl
  # see discussions in https://github.com/Homebrew/homebrew-core/pull/197727
  uses_from_macos "curl", since: :sonoma

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    # Tarball lacks `Cargo.lock` file
    system "cargo", "generate-lockfile"
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    # Ensure the correct `openssl` will be picked up.
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args
  end

  test do
    require "utils/linkage"

    cargo_error = "could not find `Cargo.toml`"
    assert_match cargo_error, shell_output("#{bin}/cargo-cinstall cinstall 2>&1", 1)
    assert_match cargo_error, shell_output("#{bin}/cargo-cbuild cbuild 2>&1", 1)

    [
      formula_opt_lib("libssh2")/shared_library("libssh2"),
      dep("libgit2").opt_lib/shared_library("libgit2"),
      dep("openssl").opt_lib/shared_library("libssl"),
      dep("openssl").opt_lib/shared_library("libcrypto"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"cargo-cbuild", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
