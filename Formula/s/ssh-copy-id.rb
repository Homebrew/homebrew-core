class SshCopyId < Formula
  desc "Add a public key to a remote machine's authorized_keys file"
  homepage "https://www.openssh.com/"
  url "https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.7p2.tar.gz"
  mirror "https://cloudflare.cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.7p2.tar.gz"
  version "10.7p2"
  sha256 "16f91007ae0b9730bafaa2d5f2ecf085e03e815d2c4283c325b4bfbb20d12460"
  license "SSH-OpenSSH"
  head "https://github.com/openssh/openssh-portable.git", branch: "master"

  livecheck do
    formula "openssh"
  end

  bottle do
    manifest_sha256 "7f6b831786768044418a579d743d003da2c72a37ee850a9707c7562c56cd8ebc"
    sha256 cellar: :any_skip_relocation, all: "9c9e8c77d016b650cd2a627ce5b84ba8ca11902c11fa597cc68a140a59551d91"
  end

  keg_only :provided_by_macos

  deny_network_access!

  def install
    bin.install "contrib/ssh-copy-id"
    man1.install "contrib/ssh-copy-id.1"
  end

  test do
    output = shell_output("#{bin}/ssh-copy-id -h 2>&1", 1)
    assert_match "identity_file", output
  end
end
