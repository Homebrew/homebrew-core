class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/f2/61/c9d49206d59be135e236a58a442fadd70b26a0ac7629b9d25ef434e54b1b/linecast-2.14.1.tar.gz"
  sha256 "bd88bb3ed7f16de33bd1bfc80934f114ae88c00594c3248b4c90b2db03e24928"
  license "MIT"

  bottle do
    manifest_sha256 "ebac73419237e6c20061db4fc5fff5c4239edfe89a4109f171f17fe55bbf8644"
    sha256 cellar: :any_skip_relocation, all: "bbe10852e9e9c22328f7ab0530773901412c59d928b81d7a150d552d0ffdd8ab"
  end

  depends_on "python@3.15"

  allow_network_access! :build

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
