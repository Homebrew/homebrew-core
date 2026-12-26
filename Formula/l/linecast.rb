class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/c9/77/ea0190a096ad595502e13321d0590ccc5534c109f38f33516e42c54dc731/linecast-2.15.2.tar.gz"
  sha256 "602d84e468b798c9ba0126257b1cb7903fa7941be1c5578e6a7d84dcc00b4c54"
  license "MIT"

  bottle do
    manifest_sha256 "38167ec77e5fb7bcc1fdb1ed7afd770dabff02f3a9517ec5f0f33b46b140eaa4"
    sha256 cellar: :any_skip_relocation, all: "8e5bd93dfcd4e0376df319750d5dce531b300b782d4d3632741dbf1d40b44cb7"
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
