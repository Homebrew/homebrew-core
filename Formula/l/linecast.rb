class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/39/ad/0c8a3c6032a12d2690529b4911da58ff67083e62f1982183d200913fd915/linecast-2.15.0.tar.gz"
  sha256 "cddb3cf5ef77374bc1b46a6ec021276bc2d2bfe5f4f5a36186f7b84b85074c90"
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
