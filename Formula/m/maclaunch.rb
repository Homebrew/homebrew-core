class Maclaunch < Formula
  desc "Manage your macOS startup items"
  homepage "https://github.com/hazcod/maclaunch"
  url "https://github.com/hazcod/maclaunch/archive/refs/tags/2.5.tar.gz"
  sha256 "b2d5f8669cd2c09096759f6472db4c8c50a3abf90581e6d629f7c5128bbfa88c"
  license "MIT"

  bottle do
    rebuild 1
    manifest_sha256 "39587a2dbc1df37d029a43b42b2487a5da72ac06b70174eaec20048b30b3e603"
    sha256 cellar: :any_skip_relocation, all: "e2e8116deaaa5e73abcb0d97dedb8d6b708b0b7cfdab81edc35c885db833522b"
  end
  depends_on :macos

  deny_network_access!

  def install
    bin.install "maclaunch.sh" => "maclaunch"
  end

  test do
    system bin/"maclaunch", "list"
  end
end
