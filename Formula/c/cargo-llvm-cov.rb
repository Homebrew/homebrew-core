class CargoLlvmCov < Formula
  desc "Cargo subcommand to easily use LLVM source-based code coverage"
  homepage "https://github.com/taiki-e/cargo-llvm-cov"
  # cannot use github tarball due to https://github.com/taiki-e/cargo-llvm-cov/pull/152#issuecomment-1107055622
  url "https://static.crates.io/crates/cargo-llvm-cov/cargo-llvm-cov-0.9.4.crate"
  sha256 "3b3c5d7dcee217b17526b88398dd92f95ff43929bc454eaaeccfced90f86f19f"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/taiki-e/cargo-llvm-cov.git", branch: "main"

  bottle do
    manifest_sha256 "601916e91142fff949dc8dc02f73ac51e652ced3f37228e2bc21628ff313e2e4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d61bfaba157ffdfff765858f503ce42d5291f6b2fb5d642713b76aa0cd8ca8b6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "59f99b294acae59f878ad33e36f28110856044b75a44cebaf8cd022aef4f2400"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "670513f1e96ac5d1ffa875cddd349ec8b5e6c335bc65d0573e0e0933121ca2aa"
    sha256 cellar: :any,                 arm64_linux:       "06215aa9ef97d4c733debcdd107b5b1aa1493d345f1ba2cc8cdb0c2721b94e59"
    sha256 cellar: :any,                 x86_64_linux:      "32e35502a66539c9de9964840e476d8785424a9349a9ce228555ba387e829cf0"
  end

  depends_on "rust" => :build
  depends_on "rustup" => :test

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    # Show that we can use a different toolchain than the one provided by the `rust` formula.
    # https://github.com/Homebrew/homebrew-core/pull/134074#pullrequestreview-1484979359
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "beta"

    system "cargo", "new", "hello_world", "--lib"
    cd "hello_world" do
      system "cargo", "llvm-cov", "--html"
    end
    assert_path_exists testpath/"hello_world/target/llvm-cov/html/index.html"
  end
end
