class SshAudit < Formula
  include Language::Python::Virtualenv

  desc "SSH server & client auditing"
  homepage "https://github.com/jtesta/ssh-audit"
  url "https://files.pythonhosted.org/packages/48/10/99a203e1340421b934ac742c8dcf389940ccb600df2034c6e13443f77033/ssh_audit-4.0.0.tar.gz"
  sha256 "9b3c14433b00b3da30a307bb463a77f83732b5e649383b9c2760b848dce0fd0e"
  license "MIT"
  head "https://github.com/jtesta/ssh-audit.git", branch: "master"

  bottle do
    manifest_sha256 "b6cf0119068cb7cb44aabfc6ab98566109bc8827793b0abcaad5cff2063de6fb"
    sha256 cellar: :any_skip_relocation, all: "6b89b0e2d6b6cf91bdcbdc63c33fc019fdba28ee5da0dc0b3b6e003a7e995b39"
  end

  depends_on "python@3.15"

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    output = shell_output("#{bin}/ssh-audit -nt 0 ssh.github.com", 1)
    assert_match "[exception] cannot connect to ssh.github.com port 22", output

    assert_match "ssh-audit v#{version}", shell_output("#{bin}/ssh-audit -h")
  end
end
