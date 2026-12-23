class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/65/45/cb6a179c17e7910a4373a5592cd666d5518126c5239b55fd1567fac325c9/linecast-2.15.1.tar.gz"
  sha256 "99942e432fda7546c8a35e2c452d75db41549e6b74cf884283bbf44bf9d56015"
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
