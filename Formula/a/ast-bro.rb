class AstBro < Formula
  desc "Fast AST-based code navigation, search, rewrite, and log squeezing"
  homepage "https://github.com/aeroxy/ast-bro"
  url "https://github.com/aeroxy/ast-bro/archive/refs/tags/4.12.0.tar.gz"
  sha256 "833b367f4b70d28e3adefcf990e217e17f90af4c0feaf02768a9bba50a81b843"
  license "MIT"
  head "https://github.com/aeroxy/ast-bro.git", branch: "main"

  bottle do
    manifest_sha256 "b9c3a9250fbc8ca165200c707350f2965f051ac6942a7a6c84c35bffe94fae83"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "202c76d2b724564186772625a974aa21600e6c376a0b0cea26cfe5aa0130d281"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0184ade1f3b05417c46186fb6399eb880debd2cd0ab53af32f9274fcdbde82b1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "98812ac896afc48a46db4e02154b6faf10266d636e4f78086cae350d9657cba5"
    sha256 cellar: :any,                 arm64_linux:       "e2bcc58a09c1c8e1c3b588abc6edecd020573aa79ce2b11b4d827fb6c1aec45d"
    sha256 cellar: :any,                 x86_64_linux:      "47487ae4f53072c10356c50f4c4edcbd6f78a69b71c375711d88c358cce5f0f5"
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
