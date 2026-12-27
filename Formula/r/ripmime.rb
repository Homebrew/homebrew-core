class Ripmime < Formula
  desc "Extract attachments out of MIME encoded email packages"
  homepage "https://pldaniels.com/ripmime/"
  url "https://github.com/inflex/ripMIME/archive/refs/tags/1.4.1.1.tar.gz"
  sha256 "720b87e0f09e6e1fe34932bf26f61bc1cf5808b8f5cf13ac5d4d2501a54f2c93"
  license "BSD-3-Clause"

  bottle do
    manifest_sha256 "56fc11c658cf313964c4cb41cdd65dbd57639719447ddbc77a3cbefcaccc4dff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b5a0ae310fccb44497bc794025986eb42a2f12c879df09e56000bc3ed93b5912"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2fa22a16c6050790beb9ebfb055b9d99a80437a0a32561fb5ae39419090bd7d0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "26e8e959a16d0b12ebe91a7f260c87deeefb1fca5e8c992b6a30b6f504d10769"
    sha256 cellar: :any,                 arm64_linux:       "ac6fb832e462502a944cd80f0383a5571b7890720d342889f0880915cb82ba29"
    sha256 cellar: :any,                 x86_64_linux:      "9619f9554bb78028e8a2474bbed03120498491c38b0acfc27df7195de4235676"
  end

  deny_network_access!

  def install
    args = %W[
      CFLAGS=#{ENV.cflags}
    ]
    args << "LIBS=-liconv" if OS.mac?
    system "make", *args
    bin.install "ripmime"
    man1.install "ripmime.1"
  end

  test do
    (testpath/"message.eml").write <<~EOS
      MIME-Version: 1.0
      Subject: Test email
      To: example@example.org
      Content-Type: multipart/mixed;
            boundary="XXXXboundary text"

      --XXXXboundary text
      Content-Type: text/plain;
      name="attachment.txt"
      Content-Disposition: attachment;
      filename="attachment.txt"
      Content-Transfer-Encoding: base64

      SGVsbG8gZnJvbSBIb21lYnJldyEK

      --XXXXboundary text--
    EOS

    system bin/"ripmime", "-i", "message.eml"
    assert_equal "Hello from Homebrew!\n", (testpath/"attachment.txt").read
  end
end
