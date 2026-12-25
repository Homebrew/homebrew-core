class Distrobox < Formula
  desc "Use any Linux distribution inside your terminal"
  homepage "https://distrobox.it/"
  url "https://github.com/89luca89/distrobox/archive/refs/tags/2.0.0.tar.gz"
  sha256 "8961851ab75f760dd64486f474d192758922ba6087bc3abf57b6cc7e356fd75a"
  license "GPL-3.0-only"
  head "https://github.com/89luca89/distrobox.git", branch: "main"

  bottle do
    manifest_sha256 "442923a801883a4c55f2c1aa76f68adafd20d1d31be51ad0a609939bb22e4e8d"
    sha256 cellar: :any_skip_relocation, all: "47c1745517891cff236b37ed263c774b7a30c871946a32987065f3486c9b44ae"
  end

  depends_on :linux

  deny_network_access!

  def install
    system "./install", "--prefix", prefix
  end

  def caveats
    <<~EOS
      Distrobox requires one of podman or docker. Do
        brew install podman
      or consult the documentation for details.
    EOS
  end

  test do
    system bin/"distrobox-create", "--dry-run"
  end
end
