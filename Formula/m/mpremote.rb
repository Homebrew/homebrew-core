class Mpremote < Formula
  include Language::Python::Virtualenv

  desc "Tool for interacting remotely with MicroPython devices"
  homepage "https://docs.micropython.org/en/latest/reference/mpremote.html"
  url "https://files.pythonhosted.org/packages/78/90/e0bd7fa7506b2481eb507e7021dceee200b7ccc960a95a5e1ced259f6e70/mpremote-1.30.0.tar.gz"
  sha256 "15a7b8147aea849156a20bca766ea0ac85aeea6f0b474f694f8afc53b2b610cd"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "057057b158b66eaf674ef6284be52cc5d1e6100dea5ea8073258e954ccfbf371"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "473071f1fc70e954d08258b295f52826843cbdafed173d79bc4c3d269d0a2491"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "473071f1fc70e954d08258b295f52826843cbdafed173d79bc4c3d269d0a2491"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "473071f1fc70e954d08258b295f52826843cbdafed173d79bc4c3d269d0a2491"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ad6d2c1b14903730c6aa412b5e27732c08b265d4ac39b6d7761719e6966df255"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "ad6d2c1b14903730c6aa412b5e27732c08b265d4ac39b6d7761719e6966df255"
  end

  depends_on "python@3.15"

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "pyserial" do
    url "https://files.pythonhosted.org/packages/1e/7d/ae3f0a63f41e4d2f6cb66a5b57197850f919f59e558159a4dd3a818f5082/pyserial-3.5.tar.gz"
    sha256 "3c77e014170dfffbd816e6ffc205e9842efb10be9f58ec16d3e8675b4925cddb"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mpremote --version")
    assert_match "no device found", shell_output("#{bin}/mpremote soft-reset 2>&1", 1)
  end
end
