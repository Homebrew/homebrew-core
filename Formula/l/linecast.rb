class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/c9/77/ea0190a096ad595502e13321d0590ccc5534c109f38f33516e42c54dc731/linecast-2.15.2.tar.gz"
  sha256 "602d84e468b798c9ba0126257b1cb7903fa7941be1c5578e6a7d84dcc00b4c54"
  license "MIT"

  bottle do
    manifest_sha256 "6906e137742eabdfb69ff3ce108d92b559c30581b61481ae3b80a8a747867599"
    sha256 cellar: :any_skip_relocation, all: "b681abd97f7e2aa8e6ae44f4838dc294d91881b15a25604844d414e2ee032ca5"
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
