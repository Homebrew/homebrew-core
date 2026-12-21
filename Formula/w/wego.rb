class Wego < Formula
  desc "Weather app for the terminal"
  homepage "https://github.com/schachmat/wego"
  url "https://github.com/schachmat/wego/archive/refs/tags/3.0.1.tar.gz"
  sha256 "5ee182f9a821f148a9e810c442bfe6f082276dc65e48782eb1d8e74c0f6ab234"
  license "ISC"
  head "https://github.com/schachmat/wego.git", branch: "master"

  bottle do
    manifest_sha256 "5cb032dce4a61c8fe820a98c2012819e481e3e07a16ad1c64bf5cca4fa6171a7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dfad73e794ba830d0a04214c16935f7632f9268b14c2d1b09a5771632abece93"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dfad73e794ba830d0a04214c16935f7632f9268b14c2d1b09a5771632abece93"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dfad73e794ba830d0a04214c16935f7632f9268b14c2d1b09a5771632abece93"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "55cd12c6de47f5c0328b4ce809bb6411ad6f3fa9768da6bb6858469da1aa97b0"
    sha256 cellar: :any,                 x86_64_linux:      "cfad7dbe4f9f51a949bcecb39ae788b2a870ec6a390479f466bfa86a8f0a4f45"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args
  end

  test do
    ENV["WEGORC"] = testpath/".wegorc"
    assert_match(/no .*API key specified./, shell_output("#{bin}/wego 2>&1", 1))
  end
end
