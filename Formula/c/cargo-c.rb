class CargoC < Formula
  desc "Helper program to build and install c-like libraries"
  homepage "https://github.com/lu-zero/cargo-c"
  url "https://github.com/lu-zero/cargo-c/archive/refs/tags/v0.10.28.tar.gz"
  sha256 "1069764333ff3ef36b8822be6a058d5241b4d12884ac003e7d66695a8a1238e9"
  license "MIT"
  revision 1
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "4aebee6e9962c28038b08dd363ef8f9d5889bacc7aa64a081f32c2178f20a33a"
    sha256 cellar: :any, arm64_golden_gate: "642dc4d30d902662ee8d4f5a90a4d98061e386823a25f5fca411e3fd70ddb41f"
    sha256 cellar: :any, arm64_tahoe:       "2aee3bf9e8a00ddcf39784ca37fdda4925fdfbaa61cf6243085993af97e4d941"
    sha256 cellar: :any, arm64_sequoia:     "d84e89f7b470edf3dc4f39266e7eb320560da5a7bfa0ca87c80b8447c92bf78c"
    sha256 cellar: :any, arm64_linux:       "b2c1955e29236c4ee746081e334237fc28f2ea45398777c48b75b4d4f412bcaa"
    sha256 cellar: :any, x86_64_linux:      "f4abf024af5d341b52381e898c80bb94703124ea62cdb5cf8ce257dc3aaeb5ce"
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
