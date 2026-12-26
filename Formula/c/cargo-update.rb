class CargoUpdate < Formula
  desc "Cargo subcommand for checking and applying updates to installed executables"
  homepage "https://github.com/nabijaczleweli/cargo-update"
  url "https://github.com/nabijaczleweli/cargo-update/archive/refs/tags/v22.1.7.tar.gz"
  sha256 "4b660af764afb26fbb31f2a74d2ef353dda810ba629c421c0ace3ff693bc4fec"
  license "MIT"
  revision 1
  head "https://github.com/nabijaczleweli/cargo-update.git", branch: "master"

  bottle do
    manifest_sha256 "d4bf59bfe31eb317743a0b236360bec9b484382831c690fce7354bcbdee51fc6"
    sha256 cellar: :any, arm64_golden_gate: "9ca7e8aa97f4dce96c2414f788eebbf9b757d7e9b1a0de503e32072fe7019df6"
    sha256 cellar: :any, arm64_tahoe:       "75b7bc64c1db22a7c6023e38e0e8c612adf904acaf53b22ea27008a1b3fb83ef"
    sha256 cellar: :any, arm64_sequoia:     "18e02b737f72a0a303dcda0da844a64f8c3f6bdfa99baeddec8e9110a07a1e30"
    sha256 cellar: :any, arm64_linux:       "4f57df75fd3a9358b7ac715e115cf12526e402db7b7a4c4e35478be69f778358"
    sha256 cellar: :any, x86_64_linux:      "f47dc2666f7e4e1af349d7eba34df41589b13f04ed6273185e7f3ac630ed3e13"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "rustup" => :test

  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`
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
    ENV["HOME"] = testpath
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
