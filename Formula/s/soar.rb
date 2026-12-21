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
    manifest_sha256 "d4f325e3d00f4c00b1e8603ac61f11e5dba1fef071ce0e216c92707543a94ea7"
    sha256 cellar: :any, arm64_linux:  "64b3c32b9b247e519fee4f82ebb2efa2cd19aec3df357387fa3dfaa35f21fe12"
    sha256 cellar: :any, x86_64_linux: "a8fedf33318b607041338f0494f3bc678d7a1d79d8d90cc10a2c10c8a989e682"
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
