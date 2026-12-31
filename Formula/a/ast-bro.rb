class AstBro < Formula
  desc "Fast AST-based code navigation, search, rewrite, and log squeezing"
  homepage "https://github.com/aeroxy/ast-bro"
  url "https://github.com/aeroxy/ast-bro/archive/refs/tags/4.14.3.tar.gz"
  sha256 "2dda84bab86480eaf98bc8843de368b53dedbd205df61b16eb29c48d9b2e47aa"
  license "MIT"
  head "https://github.com/aeroxy/ast-bro.git", branch: "main"

  bottle do
    manifest_sha256 "c1491b73022c34ac0f4dc2f4b92ac2d4a1b18cfe09fa1d6f36aeb23527f0b1e3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f074b921a796261330eacf234ce173502288039f96a52afe9cb04c1ee4af864b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "05dee8ef3170b80ec99b05a47863d0afcddadf5b4bafa3bbb30525b28da16af8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dcd778df8f7b85393b7c5d8d052f70deb5f749a12c8afa0ef75eaad6de44ff5a"
    sha256 cellar: :any,                 arm64_linux:       "0dd572245d390c9deb62b8beb8b0fd987a99ae9f3d06ef26da3bb9b65b00df35"
    sha256 cellar: :any,                 x86_64_linux:      "7330da168c4e120de951fb9ef5a822034dd10c21a2b9b99cc151d9643d59595e"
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
