class CargoLlvmCov < Formula
  desc "Cargo subcommand to easily use LLVM source-based code coverage"
  homepage "https://github.com/taiki-e/cargo-llvm-cov"
  # cannot use github tarball due to https://github.com/taiki-e/cargo-llvm-cov/pull/152#issuecomment-1107055622
  url "https://static.crates.io/crates/cargo-llvm-cov/cargo-llvm-cov-0.9.3.crate"
  sha256 "842177e9909d4e681ec04d907ed2f44001999be0d306525d2135e50966c8a245"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/taiki-e/cargo-llvm-cov.git", branch: "main"

  bottle do
    manifest_sha256 "d7e0b56e66e72597f92d7bd9cacc402adcb497da77d48a30a218f18855eeafb3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a0bfd433308dc032cae1c7fed940181f9f99d1920c04f34f12161ecb7ad26566"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e539e0ec6f8afb296332e5559e954924d9fb6e7fba8120167659273afc9d0122"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b5d2bb23946d5de3a30fe9eb3f69c7a7128b66023cc96008e260c2bf31fbded5"
    sha256 cellar: :any,                 arm64_linux:       "4d0b1c96f5d6fe81d0b26074ed815a634c1e79c4c591fd70593031d73b829430"
    sha256 cellar: :any,                 x86_64_linux:      "346d1dd52fbe6b817d8070b1ffc1801328c010d5bcf89cf5a42f39bf868eb841"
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
