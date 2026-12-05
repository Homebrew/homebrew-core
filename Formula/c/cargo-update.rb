class CargoUpdate < Formula
  desc "Cargo subcommand for checking and applying updates to installed executables"
  homepage "https://github.com/nabijaczleweli/cargo-update"
  url "https://github.com/nabijaczleweli/cargo-update/archive/refs/tags/v22.1.6.tar.gz"
  sha256 "960d21389111e404073eb7ca049a45c8867dbe867fe7a29a8f6c7c3b88907642"
  license "MIT"
  head "https://github.com/nabijaczleweli/cargo-update.git", branch: "master"

  bottle do
    manifest_sha256 "6482b7f14e119a23a12b18584229c1f991a39a7c12b77740527a8a09d5fab624"
    sha256 cellar: :any, arm64_golden_gate: "357c729e3cb19f0e35f91e5b581c9e55b65d4449bb4ff3c9274156db7dbf713d"
    sha256 cellar: :any, arm64_tahoe:       "0678a8f1eeaf1077dba06307cc1b31ade7fa05312fad3af8ec29f16133952c0d"
    sha256 cellar: :any, arm64_sequoia:     "59c4aebb3ef945da87c5c3b5e27e2f25306e34ed31aba7fe6f05938ba157ad25"
    sha256 cellar: :any, arm64_linux:       "19a0b5d16f7a9a8f663e661696f82e1f9d7015c94e307faf02ddf7cab3ab8bd6"
    sha256 cellar: :any, x86_64_linux:      "8b672822e3898c1f69d95a765be3a9262bae97f6437f576492c0430e60027ecc"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "rustup" => :test

  depends_on "libgit2"
  depends_on "libssh2"
  depends_on "openssl@4"

  uses_from_macos "curl"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # The test downloads the beta toolchain using rustup.
  allow_network_access! :test

  def fetch
    # The release does not include a `Cargo.lock`.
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
    # Show that we can use a different toolchain than the one provided by the `rust` formula.
    # https://github.com/Homebrew/homebrew-core/pull/134074#pullrequestreview-1484979359
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "beta"

    assert_match version.to_s, shell_output("cargo install-update --version")

    output = shell_output("cargo install-update -a")
    assert_match "No packages need updating", output
  end
end
