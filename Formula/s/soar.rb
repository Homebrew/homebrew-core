class Soar < Formula
  desc "Fast, modern package manager for Static Binaries, Portable Formats and more"
  homepage "https://soar.qaidvoid.dev"
  url "https://github.com/pkgforge/soar/archive/refs/tags/v0.15.1.tar.gz"
  sha256 "d930a1a8dd6120ca7805eccc415d6f837f03cc0008cb3153a98a0ff5f83f0444"
  license "MIT"
  head "https://github.com/pkgforge/soar.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e495b5af7825b2e27bfe3f54d909aa41113be7057677d2d3a38ccc5155124bdd"
    sha256 cellar: :any, arm64_linux:  "a52e48b10e88fe49fd02b04052dbdedb8bd17136b1848236982f91a65bff36a9"
    sha256 cellar: :any, x86_64_linux: "0a581b3658be6ac809bb3e7a50757e527bbb92d3a46f1c066d7845ae9f9f4b69"
  end

  depends_on "rust" => :build
  depends_on :linux

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/soar-cli")
  end

  test do
    system bin/"soar", "defconfig", "-c", "test.stav"
    assert_path_exists testpath/"test.stav"
    assert_equal "default", shell_output("#{bin}/soar -c test.stav config get settings.profile").chomp
  end
end
