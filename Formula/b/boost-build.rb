class BoostBuild < Formula
  desc "C++ build system"
  homepage "https://www.boost.org/build/"
  url "https://github.com/boostorg/build/archive/refs/tags/boost-1.93.0.tar.gz"
  sha256 "3eb731395625bcfb9df38ab4f4ec6051f2dab57a8a187999ea2fc62b37a82420"
  license "BSL-1.0"
  version_scheme 1
  compatibility_version 1
  head "https://github.com/boostorg/build.git", branch: "develop"

  livecheck do
    url :stable
    regex(/^boost[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "f374bc1b658ea24e789d3568497c838a3eae0ea986a9c096669727fe07d1d978"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "870c5cb5caca2d05951fccea10b07cf01d5ae3acf6b734c2830a3a8bdcaf8fbf"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d31db3903cd26a8e19c02c071eb74f9f74ecda838ada5d76dff9801c2436e054"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "95d501c34c2bbc0edd60eb383691b2e4eddbe378c23ca964cc1ce14c8af35dbd"
    sha256 cellar: :any,                 arm64_linux:       "27b9f9651ad51e4767116fa4daa9571412f97f5c7bfe01184809ef72b18cdbaa"
    sha256 cellar: :any,                 x86_64_linux:      "ae28b599c45bdd1755d3c003095bafa76ccff6dfb27e6e980820d3552b3d55b2"
  end

  conflicts_with "b2-tools", because: "both install `b2` binaries"

  deny_network_access!

  def install
    system "./bootstrap.sh"
    system "./b2", "--prefix=#{prefix}", "install"
  end

  test do
    (testpath/"hello.cpp").write <<~CPP
      #include <iostream>
      int main (void) { std::cout << "Hello world"; }
    CPP
    (testpath/"Jamroot.jam").write <<~JAM
      exe hello : hello.cpp ;
      install install-bin : hello : <location>"#{testpath}" ;
    JAM

    system bin/"b2", "release"
    assert_path_exists testpath/"hello"
    assert_equal "Hello world", shell_output("./hello")
  end
end
