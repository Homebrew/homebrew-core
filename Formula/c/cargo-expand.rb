class CargoExpand < Formula
  desc "Show what Rust code looks like with macros expanded"
  homepage "https://github.com/dtolnay/cargo-expand"
  url "https://github.com/dtolnay/cargo-expand/archive/refs/tags/1.0.131.tar.gz"
  sha256 "1fbff1fb93f708df48b216fe66e51e84d7c9af0d3e243e9a27e96a3c727c98bc"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/dtolnay/cargo-expand.git", branch: "master"

  bottle do
    manifest_sha256 "c377f464db613eb3761bee8bcc5364fe110790110182f7349fcd28c10410c518"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "058c62161a9c0dc7544a83e0e69abc1144bfd1633228c6c47487d5e63fdf1978"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3da3601ff220c6abc892b723587868724f52b6319000ca025b4ae4d916e4bcb6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f4bfc86bab7db57bbd1d350c5eeafa32b23bad1d6adf7d34d761d61e2f4fad39"
    sha256 cellar: :any,                 arm64_linux:       "3abe6a3629b7145e56acf9c17be644cea70e93d54de6a5564c2e79c6cdde37d0"
    sha256 cellar: :any,                 x86_64_linux:      "40cb35f995950a88204b956e35ebe5b156ecdc670cc7d036e80666a06e5d0a26"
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
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "stable"

    system "cargo", "new", "hello_world", "--lib"
    cd "hello_world" do
      output = shell_output("cargo expand 2>&1")
      assert_match "use std::prelude", output
    end
  end
end
