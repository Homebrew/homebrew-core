class Slugify < Formula
  desc "Convert filenames and directories to a web friendly format"
  homepage "https://github.com/JabberLabs/slugify"
  url "https://github.com/JabberLabs/slugify/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "f6873b062119d3eaa7d89254fc6e241debf074da02e3189f12e08b372af096e5"
  license "MIT"
  head "https://github.com/JabberLabs/slugify.git", branch: "master"

  bottle do
    rebuild 1
    manifest_sha256 "7698cb84e9cb5ac421d535883e9212076c424f97e36b7b994a5dca0bfc172b41"
    sha256 cellar: :any_skip_relocation, all: "3b484ae7b5d87f4f148f8c9395960213ed62b4cd1b82567c7bcceede23259942"
  end

  deny_network_access!

  def install
    bin.install "slugify"
    man1.install "slugify.1"
  end

  test do
    system bin/"slugify", "-n", "dry_run.txt"
  end
end
