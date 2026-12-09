class FseventWatch < Formula
  desc "macOS FSEvents client"
  homepage "https://github.com/proger/fsevent_watch"
  url "https://github.com/proger/fsevent_watch/archive/refs/tags/v0.2.tar.gz"
  sha256 "1cfd66d551bb5a7ef80b53bcc7952b766cf81ce2059aacdf7380a9870aa0af6c"
  license "MIT"
  head "https://github.com/proger/fsevent_watch.git", branch: "master"

  bottle do
    manifest_sha256 "cdb13d59baa9db0c7639b59ac83bdfaac9bf5661f33f46bd502953a0dd573408"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f6791ee8f893fe549d054e075b433727d28755aa75b6bd650ece27b35919f088"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a3847d25e0203b6edf1b64e5f05f463df21da98dda45a0ef07ad3c05b2ca82c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0a96b52b8e7a56b8ee8c83f18d8bf32c1413a79a6f22192cd11d011e8f84c392"
    sha256 cellar: :any_skip_relocation, arm64_sonoma:      "b52aa2f7b37774ad1250f27ea993c494de0e338a1e27be12c16773c41a9a69e7"
    sha256 cellar: :any_skip_relocation, arm64_ventura:     "d22101fa98bbaa37a0b7926e3ea7b0c46b55888543b06d3ad3fe3126623058bd"
    sha256 cellar: :any_skip_relocation, arm64_monterey:    "1a87436ee7bfcf74cf7c0383b32c809161fabedba58405c21d20ba591540a890"
    sha256 cellar: :any_skip_relocation, arm64_big_sur:     "677477269a68d09467089624e2a0c7047daddbbac0db208c01bed88d08595bc4"
    sha256 cellar: :any_skip_relocation, sonoma:            "44c8f929a8f338cec117eac349b21f5b719f286f52587671b995a51216a0b884"
    sha256 cellar: :any_skip_relocation, ventura:           "c6acaf3d89a88a1e1c776428193f711e4f80d1bdd244ce8eb223e5c41fab10af"
    sha256 cellar: :any_skip_relocation, monterey:          "c2b7b010f7c899dce0ee2554d4d0f9a660761c01ea9dfece15d1c11bef353957"
    sha256 cellar: :any_skip_relocation, big_sur:           "3450ed18ee786ff504e23bcd1d188511782661d49d9025be30227fefc43a30b8"
  end

  depends_on :macos

  deny_network_access!

  def install
    bin.mkpath
    system "make", "install", "PREFIX=#{prefix}", "CFLAGS=-DCLI_VERSION=\\\"#{version}\\\""
  end

  test do
    system bin/"fsevent_watch", "--version"
  end
end
