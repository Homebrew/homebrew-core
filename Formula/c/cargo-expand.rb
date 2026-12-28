class CargoExpand < Formula
  desc "Show what Rust code looks like with macros expanded"
  homepage "https://github.com/dtolnay/cargo-expand"
  url "https://github.com/dtolnay/cargo-expand/archive/refs/tags/1.0.132.tar.gz"
  sha256 "dccb7bcf516bbe7e02e98b77fecf33ee00e45d9597cbabbd1507b1711fc42a10"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/dtolnay/cargo-expand.git", branch: "master"

  bottle do
    manifest_sha256 "515e20db8389ab039d626cc6ccbb8163a16fe60da0b2a5ef8186af7defd29491"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9dfcc16ff685cced21d44a488385c268e4922f813fe8c6431cace7e31e74b38a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "173e8bb8774b21dca1709690976afa253825205accbfd3085148f14ca2e9db92"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d06dc8ab17027df79b566dce0144b174364ebbcde538a644f8decb44ca148023"
    sha256 cellar: :any,                 arm64_linux:       "d8094a8c1629dc85bf40e935a56234ce44223097a704f572283716b0830c03e8"
    sha256 cellar: :any,                 x86_64_linux:      "e0d7633356b94dd9246e5a87f5a40b02414cca9888fa08eb4f886f8da2723a47"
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
