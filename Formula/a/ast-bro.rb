class AstBro < Formula
  desc "Fast AST-based code navigation, search, rewrite, and log squeezing"
  homepage "https://github.com/aeroxy/ast-bro"
  url "https://github.com/aeroxy/ast-bro/archive/refs/tags/4.11.0.tar.gz"
  sha256 "aa1e37462f3d90137b0aefa3263070ba0257469301f30e15e54c80b222631701"
  license "MIT"
  head "https://github.com/aeroxy/ast-bro.git", branch: "main"

  bottle do
    manifest_sha256 "37f6dbbac2c2e8ed59981b8d616e90ea40cbb419570268dd59184ac9bc44c8f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "51639d4381d3fa1772fd19f7b8073c8cf4be50a7ee2a1274565d8d0ae51deaf5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d548530029eb1675e59a9c031bda24d85f916a394ffda50b213752b8b766de9b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7250835599ec92f32389c4d696254afccdd0acd934a0db7aec936458e19b4966"
    sha256 cellar: :any,                 arm64_linux:       "b35a9618ef414cbf23388764a0e520057f9787c0b88c3fa4b61a1a8281977a34"
    sha256 cellar: :any,                 x86_64_linux:      "3956d738ee252ad0ad52ab98fd9f8116ea0a7e736601a55e69e5e984f23d96a7"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    (testpath/"hello.rs").write <<~RUST
      pub struct Greeter;

      impl Greeter {
        pub fn greet(&self) -> String {
          String::from("hi")
        }
      }
    RUST

    assert_match "pub fn greet(&self) -> String  L4-6", shell_output("#{bin}/ast-bro map hello.rs")
    assert_match 'String::from("hi")', shell_output("#{bin}/sb show hello.rs greet")
  end
end
