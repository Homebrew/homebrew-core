class CargoExpand < Formula
  desc "Show what Rust code looks like with macros expanded"
  homepage "https://github.com/dtolnay/cargo-expand"
  url "https://github.com/dtolnay/cargo-expand/archive/refs/tags/1.0.129.tar.gz"
  sha256 "0bf243b0cf45c902918ef52d510d3723df16551aab27b6e9ebe182c726d6ab99"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/dtolnay/cargo-expand.git", branch: "master"

  bottle do
    manifest_sha256 "5f491d558950c19f33e197c0c7c1853793ea0fd9a65971759a1060e8d1e78419"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4b3aab27f8f18b9f645cb0d79414f9928198e4215b12f0a0a62ddd31e0094f6e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "90b646bdb9cbb944f2ce417997d516b02a18ec356e0f1bddc328d81708b481b5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "315910784402d64f217225fe7c83f9f0467518477dba5fefb15eb774acdcf7e1"
    sha256 cellar: :any,                 arm64_linux:       "ec358b61a975c8c35208b6c1f2f07d6bb20da8ee6454ee5ef3ba8abc38f2bba7"
    sha256 cellar: :any,                 x86_64_linux:      "a87c0dbb4a07e861ce8d8077b28843050b17ec9d378464cf2a990de8c4e0f99f"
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
