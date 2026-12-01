class CargoPublicApi < Formula
  desc "List and diff the public API of Rust library crates"
  homepage "https://github.com/cargo-public-api/cargo-public-api"
  url "https://github.com/cargo-public-api/cargo-public-api/archive/refs/tags/v0.53.0.tar.gz"
  sha256 "e536a7cd57b4dbe153185225f92a7280d30a40e130d212c7cb4041070bc0d346"
  license "MIT"
  head "https://github.com/cargo-public-api/cargo-public-api.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "c2ae1da9927f89873b1064220e08b27d00a90a81408cbb451c3ab5212ee1c177"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d07ed4e1ca055af125b4a3438c74642adc40a0c118a692ec42071f9a920511d6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "268ce5f7164825e89191f6d2782f7822fa37549c95e0faed2703f2b0a7bffdcd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ba5a16696f721bc982ded19153c1305f08cddf882258b9a25757c273966a0ba8"
    sha256 cellar: :any,                 arm64_linux:       "ea34f07ad09fdaf699bd8356198aebc3913615bc75952a0c7cbccb515fa37446"
    sha256 cellar: :any,                 x86_64_linux:      "d07d626d04f78a984dda833ed62fb90ac8db0df9821bcd1cff38e89ed129d43c"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "rustup" => :test

  uses_from_macos "curl"

  on_linux do
    depends_on "openssl@4" => :build
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cargo-public-api")

    generate_completions_from_executable(bin/"cargo-public-api", "completions")
  end

  test do
    # Show that we can use a different toolchain than the one provided by the `rust` formula.
    # https://github.com/Homebrew/homebrew-core/pull/134074#pullrequestreview-1484979359
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "beta"
    system "rustup", "toolchain", "install", "nightly"

    (testpath/"Cargo.toml").write <<~TOML
      [package]
      name = "test_package"
      version = "0.1.0"
      edition = "2021"
    TOML

    (testpath/"src/lib.rs").write <<~RUST
      pub fn public_function() -> i32 {
        42
      }
    RUST

    output = shell_output("#{bin}/cargo-public-api diff")
    assert_match "Added items to the public API", output

    assert_match version.to_s, shell_output("#{bin}/cargo-public-api --version")
  end
end
