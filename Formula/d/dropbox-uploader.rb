class DropboxUploader < Formula
  desc "Bash script for interacting with Dropbox"
  homepage "https://www.andreafabrizi.it/2016/01/01/Dropbox-Uploader/"
  url "https://github.com/andreafabrizi/Dropbox-Uploader/archive/refs/tags/1.0.tar.gz"
  sha256 "8c9be8bd38fb3b0f0b4d1a863132ad38c8299ac62ecfbd1e818addf32b48d84c"
  license "GPL-3.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "641d80ac98b89f6de320c6212656bf181234200de08651eec7ea46b15d7327a9"
    sha256 cellar: :any_skip_relocation, all: "7c75671b625c28098f9e47ca1290b976943c041666e1250798f2a0cc5d73135d"
  end

  deny_network_access!

  def install
    bin.install "dropbox_uploader.sh", "dropShell.sh"
  end

  test do
    (testpath/".dropbox_uploader").write <<~EOS
      APPKEY=a
      APPSECRET=b
      ACCESS_LEVEL=sandbox
      OAUTH_ACCESS_TOKEN=c
      OAUTH_ACCESS_TOKEN_SECRET=d
    EOS
    pipe_output("#{bin}/dropbox_uploader.sh unlink", "y\n")
  end
end
