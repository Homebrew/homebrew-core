class CargoUpdate < Formula
  desc "Cargo subcommand for checking and applying updates to installed executables"
  homepage "https://github.com/nabijaczleweli/cargo-update"
  url "https://github.com/nabijaczleweli/cargo-update/archive/refs/tags/v22.1.8.tar.gz"
  sha256 "56bbbc1f8591ded2f650b8c33216df1d4cd98122a3103ae41678278e9fa242d2"
  license "MIT"
  revision 1
  head "https://github.com/nabijaczleweli/cargo-update.git", branch: "master"

  bottle do
    manifest_sha256 "881d43d1b381271350f33bee37423e1e735966ebf4a967dcd0352e3ee2b3fc40"
    sha256 cellar: :any, arm64_golden_gate: "ffc28dfaa4f4669391b1aba9e975ffb1cddcef3f653e03ea1b4086d9584d47b3"
    sha256 cellar: :any, arm64_tahoe:       "fa582db7b91e18871287563f7370f7789588bb1e6f3238672d32c38d728a0559"
    sha256 cellar: :any, arm64_sequoia:     "5c76e9776b97655e5ccace0dead4af11706cdcc17b1163ae9bc19ff0fd56fbe0"
    sha256 cellar: :any, arm64_linux:       "3f6e43f5bd88774cfa78268b74d41b88b81d1ce87e44d3538f394590a0da5aff"
    sha256 cellar: :any, x86_64_linux:      "45cbd20a999b4a87914f934f5490c9993fa2263fe93be95c727a63d2d0122f2e"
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

  # Support libgit2 2.0
  patch do
    url "https://github.com/nabijaczleweli/cargo-update/commit/c11b49cff789241dfa76cf4174e3e349aec3743a.patch?full_index=1"
    sha256 "7e60d61d9158b61f2975fe182157d3cdfd41f9436601b92cc2f2b9c792b8b00c"
    type :unofficial
    resolves "https://github.com/nabijaczleweli/cargo-update/pull/357"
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
    # `cargo-update` fails if `CARGO_HOME` does not exist.
    ENV["CARGO_INSTALL_ROOT"] = testpath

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
