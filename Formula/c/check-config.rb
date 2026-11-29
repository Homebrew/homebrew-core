class CheckConfig < Formula
  desc "Declarative tool that verifies/sets your configuration files"
  homepage "https://github.com/mrijken/check-config"
  url "https://github.com/mrijken/check-config/archive/refs/tags/v0.9.14.tar.gz"
  sha256 "962e883707f3aba7dfe6e5cbcab7cdf936df66554a9b6f4489126cb30274ed1b"
  license "MIT"

  head "https://github.com/mrijken/check-config.git", branch: "main"

  depends_on "rust" => :build

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/check-config --version")
  end
end
