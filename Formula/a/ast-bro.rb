class AstBro < Formula
  desc "Fast AST-based code navigation, search, rewrite, and log squeezing"
  homepage "https://github.com/aeroxy/ast-bro"
  url "https://github.com/aeroxy/ast-bro/archive/refs/tags/4.14.1.tar.gz"
  sha256 "629ffd06d698940ebf4f7e8533f8403adf863ae6e57a3f338c7e51ad5a625c37"
  license "MIT"
  head "https://github.com/aeroxy/ast-bro.git", branch: "main"

  bottle do
    manifest_sha256 "96ed5ab49a43fafa0f10a29462c469f5763e48aec20e068542296a867a2f2575"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "de1b4b37ec74d1ba84511ef29d1ac926651a6fdf171b1c0f25b5cd3ae2f9e476"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ffccc195e381ad1d65857eae8fef3ac9a24369a81edd6a40927980b46a0aff2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f0a630583f29ad554ff5f46d0590375a3252be99b9238cb81b91d7353492da5b"
    sha256 cellar: :any,                 arm64_linux:       "b75955e5fdb7525d00066bf9c429d1ebabad79f3495a302cd91397cf237d8fa4"
    sha256 cellar: :any,                 x86_64_linux:      "2e14571f704d1563226acdfe8364c7d9385719d13516f0b23536b4b8da9edd34"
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
