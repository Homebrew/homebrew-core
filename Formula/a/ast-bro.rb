class AstBro < Formula
  desc "Fast AST-based code navigation, search, rewrite, and log squeezing"
  homepage "https://github.com/aeroxy/ast-bro"
  url "https://github.com/aeroxy/ast-bro/archive/refs/tags/4.14.3.tar.gz"
  sha256 "2dda84bab86480eaf98bc8843de368b53dedbd205df61b16eb29c48d9b2e47aa"
  license "MIT"
  head "https://github.com/aeroxy/ast-bro.git", branch: "main"

  bottle do
    manifest_sha256 "1b58ef964fca17107996dce8537e4748b71d5cc1ba2d1dc21d3368c946cb9614"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f872e3f1f94b49dff380b26739ece45fa7a8b485e4dcb9c3ed093a551705f993"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "faaa6bc95e1bcf5e5a7738e72ef4d0cf0f61a903e236d9a592c077580158e10b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "62651df44572366ab3259b747034771c178c7f40da8dbebe9c838355e60b85a4"
    sha256 cellar: :any,                 arm64_linux:       "473b218f2bc776275f37b9b58877c462d60194b4c0b9bbf8713ba259c2e8f955"
    sha256 cellar: :any,                 x86_64_linux:      "ad96d1213896ef9999fdedf781e5f8077049680557ab3ecc6ab7d8fb4d0adba1"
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
