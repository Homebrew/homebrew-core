class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/61/11/070bc1e47a27585ad173a234ab5be65438e955bc7afdb11955df3062ebff/linecast-2.14.0.tar.gz"
  sha256 "86123b8b07cfdc81fe067b7d5db64e7172a13750b57dbd8517941797956612b6"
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
