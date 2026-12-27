class AstBro < Formula
  desc "Fast AST-based code navigation, search, rewrite, and log squeezing"
  homepage "https://github.com/aeroxy/ast-bro"
  url "https://github.com/aeroxy/ast-bro/archive/refs/tags/4.13.0.tar.gz"
  sha256 "85f4d0dda19571a589a093302a35c8771504a2a2873c7ff5afb081939bf9270e"
  license "MIT"
  head "https://github.com/aeroxy/ast-bro.git", branch: "main"

  bottle do
    manifest_sha256 "ae6bb8f5eb6106d94963b58878fd8e4bdf65f21beca69a8411d578736f6694f2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "596e8b0bc65a86428372218a35af01f8f9a1dbe4e40dd66dc4b8b90a1f9fccbf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8261c37af55294d139a6e4c33f62ba7caa3c6f00fe7ebde348518c99a44d7827"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9714ac750a9a249596179e5450623df61ef02efc162e19c45dd3b862bd52a3d6"
    sha256 cellar: :any,                 arm64_linux:       "85318a212a2bbad5cb5b105d5e7751f0750b4cc6adec4c92e812ce365b9eb7b6"
    sha256 cellar: :any,                 x86_64_linux:      "6c70b2fdaedbfb959941842b71578eaad0c7b37a85f814431395117231fd5b00"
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
