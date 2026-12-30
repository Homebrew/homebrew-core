class CargoUdeps < Formula
  desc "Find unused dependencies in Cargo.toml"
  homepage "https://github.com/est31/cargo-udeps"
  url "https://github.com/est31/cargo-udeps/archive/refs/tags/v0.1.61.tar.gz"
  sha256 "c50b60817cf112fb8cfd4272bbdd3c342947c72aeb60435c87d45d197da96e77"
  license any_of: ["Apache-2.0", "MIT"]
  revision 2

  bottle do
    manifest_sha256 "3e43c6bd0aa9e1bad6549edd18de9430194808ab01abff46b71dfa32c9a0658b"
    sha256 cellar: :any, arm64_golden_gate: "551be3ad78ed8efe2aa987949939fc6026b6dec5e3b292f4449d00b1a5ba5066"
    sha256 cellar: :any, arm64_tahoe:       "26971e81aab8bac1d7ed131976d006178219072df3fc97f609a6b17fa38af8dd"
    sha256 cellar: :any, arm64_sequoia:     "a59aba38850fb8ab95edb1a21d5b9ac502e7d9138b0ab907c6ac0247a8fc64e6"
    sha256 cellar: :any, arm64_linux:       "73b9688a1451032bf11c108f8ba38c18ef613ad4d36440ec07b4961f31756f16"
    sha256 cellar: :any, x86_64_linux:      "8a17f1c4e4e9c3f2c044db06d37628540c070779a9fc362687aa7ae752d62ec9"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "rustup" => :test
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/rust-lang/rust/issues/167894
  depends_on "libssh2"
  depends_on "openssl@4"

  uses_from_macos "curl"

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
    ENV["OPENSSL_DIR"] = dep("openssl").opt_prefix

    system "cargo", "install", "--no-default-features", *std_cargo_args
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
      (crate/"src/main.rs").write "// Dummy file"
      (crate/"Cargo.toml").write <<~TOML
        [package]
        name = "demo-crate"
        version = "0.1.0"

        [dependencies]
        clap = "3"
      TOML

      output = shell_output("cargo udeps 2>&1", 101)
      # `cargo udeps` can be installed on Rust stable, but only runs with cargo with `cargo +nightly udeps`
      assert_match "error: the option `Z` is only accepted on the nightly compiler", output
    end

    [
      formula_opt_lib("libssh2")/shared_library("libssh2"),
      dep("libgit2").opt_lib/shared_library("libgit2"),
      dep("openssl").opt_lib/shared_library("libssl"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"cargo-udeps", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
