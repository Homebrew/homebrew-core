class Nufmt < Formula
  desc "Formatter for Nushell scripts"
  homepage "https://github.com/nushell/nufmt"
  url "https://github.com/nushell/nufmt/archive/refs/tags/v0.1.7.tar.gz"
  sha256 "b4b67cb3fa9d81bbc4825cff72ddc93687503f13d6a94c4ebe842199cd9d22a8"
  license "MIT"
  head "https://github.com/nushell/nufmt.git", branch: "main"

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_equal "let x = 42\n", pipe_output("#{bin}/nufmt --stdin", "let   x   =   42\n", 0)
  end
end
