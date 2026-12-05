class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/61/11/070bc1e47a27585ad173a234ab5be65438e955bc7afdb11955df3062ebff/linecast-2.14.0.tar.gz"
  sha256 "86123b8b07cfdc81fe067b7d5db64e7172a13750b57dbd8517941797956612b6"
  license "MIT"

  bottle do
    manifest_sha256 "51593f4d07fc20e25c7e38767b13290de72adca298eeb8af7f728ef1f62cb505"
    sha256 cellar: :any_skip_relocation, all: "ef72df130dafa38eb72733a8424ace2c2bdf7ec44a9ecad0adf5dd70ee1f2c6f"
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
