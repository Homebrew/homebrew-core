class CargoUpdate < Formula
  desc "Cargo subcommand for checking and applying updates to installed executables"
  homepage "https://github.com/nabijaczleweli/cargo-update"
  url "https://github.com/nabijaczleweli/cargo-update/archive/refs/tags/v22.1.8.tar.gz"
  sha256 "56bbbc1f8591ded2f650b8c33216df1d4cd98122a3103ae41678278e9fa242d2"
  license "MIT"
  revision 1
  head "https://github.com/nabijaczleweli/cargo-update.git", branch: "master"

  bottle do
    manifest_sha256 "e0d00607262569fbcc6c5882e6958275f362b45bf606a422db723b353cf8e260"
    sha256 cellar: :any, arm64_golden_gate: "4d0ffd0f988575afa53a5f56a43c7550288b6eab5aeeef7d1f5d955de88749d8"
    sha256 cellar: :any, arm64_tahoe:       "e97b627e5f0010fd326a81bddd30cbcf85307577e53c45310599b03db48a78b9"
    sha256 cellar: :any, arm64_sequoia:     "1881c077686e2550417a8a8b02f5a8359dc8d6b930f6982d70e59fad05f7d645"
    sha256 cellar: :any, arm64_linux:       "d7f0d8f85804f4fdd5f63abfb6cc65f8c48f180af83623c4d4acdf73701e6de8"
    sha256 cellar: :any, x86_64_linux:      "b914d944dad9009e2f16b0d2b6db2e184ed3978f6698a3bef2bf30b4d70ae4ad"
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
