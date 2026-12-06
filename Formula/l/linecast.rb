class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/f2/61/c9d49206d59be135e236a58a442fadd70b26a0ac7629b9d25ef434e54b1b/linecast-2.14.1.tar.gz"
  sha256 "bd88bb3ed7f16de33bd1bfc80934f114ae88c00594c3248b4c90b2db03e24928"
  license "MIT"

  bottle do
    manifest_sha256 "e1cd8a08612e4fd8414d8687b884c6d0ccea66391f00e99921434f17f03045a5"
    sha256 cellar: :any_skip_relocation, all: "a31f89b4a02af9ea367436b498591821db983aa7a8dd1a1bf8ed1bff124c3219"
  end

  depends_on "python@3.15"

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/linecast --version")

    output = shell_output("#{bin}/linecast sunshine --location 43.657,-70.258 --json")
    assert_match '"schema": 1', output
    assert_match '"sunrise":', output
    assert_match '"sunset":', output
  end
end
