class CargoExpand < Formula
  desc "Show what Rust code looks like with macros expanded"
  homepage "https://github.com/dtolnay/cargo-expand"
  url "https://github.com/dtolnay/cargo-expand/archive/refs/tags/1.0.128.tar.gz"
  sha256 "55e1870d2d3283f0bb65168018994751f06a126f214814dc385e58d950a02fe2"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/dtolnay/cargo-expand.git", branch: "master"

  bottle do
    manifest_sha256 "c5db22bc4ca4f0c92b25f025e68648c9fa87d611ed27d1bec93c4c586815726c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "41c8e7805c5812653add06b4dfdf7761cc7eff67a8a865e650b27a8581c0330e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "afb64c14f17fccd0fef70c069e4a31b552e40671f4d27e69ce1c96b08dbfd74b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e6ac2eb306c36d6eaa918946ae02ab47dc0ffc79cdc7b3a16c86055fff414d5c"
    sha256 cellar: :any,                 arm64_linux:       "f8ed19cf23356e2a382c18548df7f0730636de9ef28ee09193002016c0836c8a"
    sha256 cellar: :any,                 x86_64_linux:      "2bec8431ea6c102d96fb41fe14fca589d6520ff86990887ac98edc3f833ddafb"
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
