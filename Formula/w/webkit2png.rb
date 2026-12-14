class Webkit2png < Formula
  desc "Create screenshots of webpages from the terminal"
  homepage "https://www.paulhammond.org/webkit2png/"
  url "https://github.com/paulhammond/webkit2png/archive/refs/tags/v0.7.tar.gz"
  sha256 "9b810edb6f54cc23ba86b0212f203e6c3bbafc3cbdb62b9c33887548c91015bf"
  license "MIT"

  bottle do
    manifest_sha256 "5c91de8ebd1a2844cda581d5e5bbd6af170d2a4c85151665ea2b9bcefcaf623f"
    sha256 cellar: :any_skip_relocation, all: "ad209d841f88f9b5d3a969e2493d853237c89234bd09dfc3d1aa2106832d2d7d"
  end

  # requires Python 2, see https://github.com/paulhammond/webkit2png/issues/108
  deprecate! date: "2025-03-21", because: :unsupported
  disable! date: "2026-03-21", because: :unsupported

  # Requires Quartz, as well as other potentially Mac-only libraries
  depends_on :macos

  allow_network_access! [:build, :test]

  def install
    bin.install "webkit2png"
  end

  test do
    system bin/"webkit2png", "--version"
  end
end
