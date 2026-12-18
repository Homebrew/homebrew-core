class Vermin < Formula
  include Language::Python::Virtualenv

  desc "Concurrently detect the minimum Python versions needed to run code"
  homepage "https://github.com/netromdk/vermin"
  url "https://files.pythonhosted.org/packages/28/5c/bf551b0f7fa891764451443aa69eec3d41b3db8d2db8d80973ac19a33b3e/vermin-1.9.3.tar.gz"
  sha256 "ea3e7aab97a77544d416d64bf3827950ef88d74c288736fdf366a87190874b43"
  license "MIT"
  head "https://github.com/netromdk/vermin.git", branch: "master"

  bottle do
    manifest_sha256 "67319668bdc04cd57523d54e34f3e718d36e3df0a1eab9e6f82d0439e98b1433"
    sha256 cellar: :any_skip_relocation, all: "b49754dd49b8dbf35a2670fa152fbe999a40116b3dd46afdaa61c55e335788b9"
  end

  depends_on "python-setuptools" => :build
  depends_on "python@3.15"

  deny_network_access!

  def install
    venv = virtualenv_create(libexec, python3)
    venv.pip_install_and_link(buildpath, build_isolation: false)
  end

  test do
    assert_equal <<~EOS, shell_output("#{bin}/vermin --no-parse-comments #{bin}/vermin")
      Minimum required versions: ~2, ~3
      Note: Not enough evidence to conclude it won't work with Python 2 or 3.
    EOS

    assert_match version.to_s, shell_output("#{bin}/vermin --version")
  end
end
