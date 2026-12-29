class AstBro < Formula
  desc "Fast AST-based code navigation, search, rewrite, and log squeezing"
  homepage "https://github.com/aeroxy/ast-bro"
  url "https://github.com/aeroxy/ast-bro/archive/refs/tags/4.14.1.tar.gz"
  sha256 "629ffd06d698940ebf4f7e8533f8403adf863ae6e57a3f338c7e51ad5a625c37"
  license "MIT"
  head "https://github.com/aeroxy/ast-bro.git", branch: "main"

  bottle do
    manifest_sha256 "a97d8200942ed534e0a6253aa6427918756e09fadbe6a89d73a04c5297c3a619"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5ff8058bb04b6d9b8e428d742882d3d039921da5e4fde1a575a0f61f7b87c763"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "494e9ede819315693e9efaceebde0639b55c1e5da3b8bdffc0ed3349e872a369"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8dc2db54e71323918ee98191d54a2d98e2ea77d1b17316cc06b1bd392279b994"
    sha256 cellar: :any,                 arm64_linux:       "22fe1e82c027447333f1ca097dfc4d81dcbb25f2c893a5d96f02fe704dc1ccfb"
    sha256 cellar: :any,                 x86_64_linux:      "7c0c15e53eb500fa57520c7e1e2b62bb7ba1b20d329f9747053ddbd71a4fa9cf"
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
