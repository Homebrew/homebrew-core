class SshCopyId < Formula
  desc "Add a public key to a remote machine's authorized_keys file"
  homepage "https://www.openssh.com/"
  url "https://cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.7p1.tar.gz"
  mirror "https://cloudflare.cdn.openbsd.org/pub/OpenBSD/OpenSSH/portable/openssh-10.7p1.tar.gz"
  version "10.7p1"
  sha256 "16f91007ae0b9730bafaa2d5f2ecf085e03e815d2c4283c325b4bfbb20d12460"
  license "SSH-OpenSSH"
  head "https://github.com/openssh/openssh-portable.git", branch: "master"

  livecheck do
    formula "openssh"
  end

  bottle do
    manifest_sha256 "fa1cd953e5b143735cb2962f0d028142364d11013f0100e1194140b17430167a"
    sha256 cellar: :any_skip_relocation, all: "b877311a14df7cced2cc07321f6b489e8f47adffafa0c7f80cfcb609be36f8b4"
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
