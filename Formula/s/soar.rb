class Soar < Formula
  desc "Fast, modern package manager for Static Binaries, Portable Formats and more"
  homepage "https://soar.qaidvoid.dev"
  url "https://github.com/pkgforge/soar/archive/refs/tags/v0.15.0.tar.gz"
  sha256 "942e9aa9e34dbe696c11ace35ca35859a73560b3cf3c155155fc233ca19699ff"
  license "MIT"
  head "https://github.com/pkgforge/soar.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "809cb6978f753692f70f84a73388e98583d35f14b8f770e19b2ba4ee28d0f151"
    sha256 cellar: :any, arm64_linux:  "8094dd1cd0b1940e508c7d333e7f72f675c65d2888894fa2f36acfe2611bd8c3"
    sha256 cellar: :any, x86_64_linux: "a6ae3e3e0beb6b98d47bda29591581d2b93814eac6fecac44a122ba9a9c22d2e"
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
