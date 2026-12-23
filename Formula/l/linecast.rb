class Linecast < Formula
  include Language::Python::Virtualenv

  desc "Weather, tides, the sun, the moon, and maps, drawn for the terminal"
  homepage "https://github.com/ashuttl/linecast"
  url "https://files.pythonhosted.org/packages/65/45/cb6a179c17e7910a4373a5592cd666d5518126c5239b55fd1567fac325c9/linecast-2.15.1.tar.gz"
  sha256 "99942e432fda7546c8a35e2c452d75db41549e6b74cf884283bbf44bf9d56015"
  license "MIT"

  bottle do
    manifest_sha256 "4494df78da8353999913b01dd44b6704983c8ffb850905313e418c7640a79a5d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "46a07ee38f0d87a2ed6420cb74128249f567aff0eab27f1aa49d7e3bc8c9d9c2"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "46a07ee38f0d87a2ed6420cb74128249f567aff0eab27f1aa49d7e3bc8c9d9c2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "46a07ee38f0d87a2ed6420cb74128249f567aff0eab27f1aa49d7e3bc8c9d9c2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "328638f26f694c866d33d9dafc5f43fe662c316687b6fb41d26477ae25d4a8cc"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "46a07ee38f0d87a2ed6420cb74128249f567aff0eab27f1aa49d7e3bc8c9d9c2"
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
