class CargoOutdated < Formula
  desc "Cargo subcommand for displaying when Rust dependencies are out of date"
  homepage "https://github.com/kbknapp/cargo-outdated"
  url "https://github.com/kbknapp/cargo-outdated/archive/refs/tags/v0.20.0.tar.gz"
  sha256 "dca410981933dff2021e4c7606c6a8aeb13bf67ed9efed6068cb8d6befab3b69"
  license "MIT"
  revision 1
  head "https://github.com/kbknapp/cargo-outdated.git", branch: "master"

  bottle do
    manifest_sha256 "d0087a42ef253cc27c0eb8e8c6ef3453fd8c8450c2584304370859b9cfedfe11"
    sha256 cellar: :any, arm64_golden_gate: "8f4374206404c0b9a8bb7ce3c2d5780b412fdedd562d4237590f1d2a037c3351"
    sha256 cellar: :any, arm64_tahoe:       "d706830c6ef9a248e27b4393bcbea7b9f2e1fc721067c9f62ca07b00e50b08ed"
    sha256 cellar: :any, arm64_sequoia:     "038b1aa0b1363de9544b82b73ece2c3885053d853af9e2e5f8c0d6b346e71ec5"
    sha256 cellar: :any, arm64_linux:       "d19f13d0807cad17b525e688583b21d9d5d5fd36b3e39cf944ff1fe7e0075107"
    sha256 cellar: :any, x86_64_linux:      "a85e69618dc2de39847900e09713f47bec28bb46cd854caec7b17999821f4749"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "rustup" => :test
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/rust-lang/rust/issues/167894
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", *std_cargo_args
  end

  test do
    require "utils/linkage"

    # Show that we can use a different toolchain than the one provided by the `rust` formula.
    # https://github.com/Homebrew/homebrew-core/pull/134074#pullrequestreview-1484979359
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "beta"

    crate = testpath/"demo-crate"
    mkdir crate do
      (crate/"Cargo.toml").write <<~TOML
        [package]
        name = "demo-crate"
        version = "0.1.0"

        [lib]
        path = "lib.rs"

        [dependencies]
        libc = "0.1"
      TOML

      (crate/"lib.rs").write "use libc;"

      output = shell_output("cargo outdated 2>&1")
      # libc 0.1 is outdated
      assert_match "libc", output
    end

    [
      dep("libgit2").opt_lib/shared_library("libgit2"),
      dep("openssl").opt_lib/shared_library("libssl"),
      dep("openssl").opt_lib/shared_library("libcrypto"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"cargo-outdated", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
