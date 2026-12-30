class CargoRelease < Formula
  desc "Cargo subcommand `release`: everything about releasing a rust crate"
  homepage "https://github.com/crate-ci/cargo-release"
  url "https://github.com/crate-ci/cargo-release/archive/refs/tags/v1.1.7.tar.gz"
  sha256 "7ab7319bc32972954e1c71314ce32f4b475d4819df26aac9a829b36aebf54f84"
  license any_of: ["Apache-2.0", "MIT"]
  revision 1
  head "https://github.com/crate-ci/cargo-release.git", branch: "main"

  bottle do
    manifest_sha256 "d8cc31680d620bde36950540118bb4a7be35517a24f28fcf62b8b0296806a288"
    sha256 cellar: :any, arm64_golden_gate: "303db670fe449cddd3693a0267a73a976369cecbacc3057095b8221341717f6b"
    sha256 cellar: :any, arm64_tahoe:       "f091f42b3ec3a842ea1336e630f98b68d7910edceab588de761c3edc4163dc57"
    sha256 cellar: :any, arm64_sequoia:     "16e4f1d27262d127a89882ea81eae87c378547d6154a385d7c26db4b5c7ccb2d"
    sha256 cellar: :any, arm64_linux:       "44db67178c00d11754166432ea451fe50882fb06fbd3c96163c024e5a605dcdb"
    sha256 cellar: :any, x86_64_linux:      "070449119c65391da668fe0c6aa0b5bd17c6f41de348be31551a7a9cd38df09c"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "rustup" => :test
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/rust-lang/rust/issues/167894

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"
    ENV["LIBSSH2_SYS_USE_PKG_CONFIG"] = "1"
    system "cargo", "install", "--no-default-features", *std_cargo_args
  end

  test do
    require "utils/linkage"

    # Show that we can use a different toolchain than the one provided by the `rust` formula.
    # https://github.com/Homebrew/homebrew-core/pull/134074#pullrequestreview-1484979359
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "beta"

    system "cargo", "new", "hello_world", "--bin"
    cd "hello_world" do
      assert_match "tag = true", shell_output("cargo release config 2>&1").chomp
    end

    [
      dep("libgit2").opt_lib/shared_library("libgit2"),
    ].each do |library|
      assert Utils.binary_linked_to_library?(bin/"cargo-release", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
