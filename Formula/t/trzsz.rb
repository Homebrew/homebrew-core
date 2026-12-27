class Trzsz < Formula
  include Language::Python::Virtualenv

  desc "Simple file transfer tools, similar to lrzsz (rz/sz), and compatible with tmux"
  homepage "https://trzsz.github.io"
  url "https://files.pythonhosted.org/packages/72/72/3dd57cbecaff856f8881b3ab60cf34ac2319fd3484c4d1d91fa1df87a66a/trzsz-1.1.8.tar.gz"
  sha256 "00cf96e3baf73904e0c48037d1dd6faf37242218612c0736eac81e4c092f51be"
  license "MIT"

  bottle do
    manifest_sha256 "a3b1c27415a084c0e479573dc97af0b71e7ca4d1be0fb8c35470d10753e5b915"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "119c46b5e0526f9dfe1a29db59e317e3479a6f4992906ecb4c162b3b09506a7f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d1fe94101e2412a373ebad8beffce0cb51ec4d3c130853a0ca0d4788690a9c3"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0100f54b432e0463b040d8650e74f555138e361ba8dd9e33d43e0b7ee782487a"
    sha256 cellar: :any,                 arm64_linux:       "642aa32d1b72d27b653bd4f7c050321a2ca59709a5fc8495afc6bab7dc4f1d19"
    sha256 cellar: :any,                 x86_64_linux:      "a9e9000c24ab65cdbfa47a8108749ce4fe8dfd7b6cd582c42868634c514affc1"
  end

  depends_on "python@3.15"

  conflicts_with "trzsz-go", because: "both install `trz`, `tsz` binaries"

  pypi_packages extra_packages: "trzsz-iterm2"

  resource "iterm2" do
    url "https://files.pythonhosted.org/packages/a9/39/ab8e62119a99cb46ccf315ae0282ea7537cc550c66a9dfdae5fc9f57b3b4/iterm2-2.33.tar.gz"
    sha256 "dc04a799e125d058f18b378f190258e459ed7dba8c3abdacc283d7112e5e1b80"
  end

  resource "protobuf" do
    url "https://files.pythonhosted.org/packages/d9/89/5b8517baa72f84a67b8a307ba953c91057af618bf40bf676f3c03551f8f0/protobuf-7.36.2.tar.gz"
    sha256 "497d0463ff3316681da6c0b9e8d06cb465d61abce00b613ab42226175644d1bb"
  end

  resource "trzsz-iterm2" do
    url "https://files.pythonhosted.org/packages/8b/f1/aa2dde485e3b37db9e2b556a6cf9a466268011a598b906a12a768e0f0202/trzsz_iterm2-1.1.8.tar.gz"
    sha256 "529ca8c89afc9a4d50f61e3308e74cec664c41602a00b0765de6514fa686e867"
  end

  resource "trzsz-libs" do
    url "https://files.pythonhosted.org/packages/b3/41/937ca7e5d8beea75f525b1ee2f96404b632b196897eb05f11b05713e675b/trzsz_libs-1.1.8.tar.gz"
    sha256 "05548327c4e0b1fb66debee0d18b2a5598ab006a7aa312f4bc987694e3e92f8c"
  end

  resource "trzsz-svr" do
    url "https://files.pythonhosted.org/packages/65/b3/12d88e9fa055ed16b0007986d1a76cb2c7128aefa2c58b82d83b8d3d6c6d/trzsz_svr-1.1.8.tar.gz"
    sha256 "d69d6bcf09f67022a9b3bbb8b29cb06d90329de50c3278f1a51b402adc7f4d20"
  end

  resource "websockets" do
    url "https://files.pythonhosted.org/packages/75/79/590c5f0cc7d1661195aeefccb0e342b79f4c77d368d526d028821a390332/websockets-17.4.tar.gz"
    sha256 "09d3939b70df0c8ad2da145ebd50978bccaee1d565e838b0e7921a34d38571eb"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
    bin.install_symlink libexec/"bin/trz"
    bin.install_symlink libexec/"bin/tsz"
    bin.install_symlink libexec/"bin/trzsz-iterm2"
  end

  test do
    assert_match "trz (trzsz) py #{version}", shell_output("#{bin}/trz -v")
    assert_match "tsz (trzsz) py #{version}", shell_output("#{bin}/tsz -v")
    assert_match "trzsz-iterm2 (trzsz) py #{version}", shell_output("#{bin}/trzsz-iterm2 -v")

    touch "tmpfile"
    assert_match "Not a directory", shell_output("#{bin}/trz tmpfile 2>&1")

    rm "tmpfile"
    assert_match "No such file", shell_output("#{bin}/tsz tmpfile 2>&1")

    assert_match "arguments are required", shell_output("#{bin}/trzsz-iterm2 2>&1", 2)
  end
end
