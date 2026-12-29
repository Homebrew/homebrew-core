class Puzzles < Formula
  desc "Collection of one-player puzzle games"
  homepage "https://www.chiark.greenend.org.uk/~sgtatham/puzzles/"
  # Extract https://www.chiark.greenend.org.uk/~sgtatham/puzzles/puzzles.tar.gz to get the version number
  url "https://www.chiark.greenend.org.uk/~sgtatham/puzzles/puzzles-20261229.0cc7c85.tar.gz"
  version "20261229.0cc7c85"
  sha256 "1ea99e7404dde7de8261f8532f1af53233946b8d06deed25a6bfbef42b1448a8"
  license "MIT"
  head "https://git.tartarus.org/simon/puzzles.git", branch: "main"

  # There's no directory listing page and the homepage only lists an unversioned
  # tarball. The Git repository doesn't report any tags when we use that. The
  # version in the footer of the first-party documentation seems to be the only
  # available source that's up to date (as of writing).
  livecheck do
    url "https://www.chiark.greenend.org.uk/~sgtatham/puzzles/doc/"
    regex(/version v?(\d{6,8}(?:\.\h{7}+)?)/i)
  end

  bottle do
    manifest_sha256 "641f7db0d81c91f219bdc564a124d6864336c0b91ee307c4944675b60b29f9ae"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "accef57269202f88d542d87ff380090ce3bb3207a9a5baf2ffbdedb8efe96440"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "dbf4266d7a27963424d36648869fd6e61d00ddb3a689046629c11fb20176c71c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c273a759b51be2f1a69791152b162895fc1f28db63bd9aea48e523b59df0c3f9"
    sha256                               arm64_linux:       "eb09860fafb6721f12fe489cae9732e0306bb088f1276bb3b56b324cf3ba75d0"
    sha256                               x86_64_linux:      "350e136053c99f8c354eabb571c0f51b4bf2297aea7585d68816e0b0c129313e"
  end

  depends_on "cmake" => :build
  depends_on "halibut" => :build

  on_linux do
    depends_on "imagemagick" => :build
    depends_on "pkgconf" => :build
    depends_on "cairo"
    depends_on "gdk-pixbuf"
    depends_on "glib"
    depends_on "gtk+3"
    depends_on "pango"
  end

  conflicts_with "samba", because: "both install `net` binaries"

  deny_network_access!

  def install
    # Disable universal binaries
    inreplace "cmake/platforms/osx.cmake", "set(CMAKE_OSX_ARCHITECTURES arm64 x86_64)", "" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    bin.write_exec_script prefix/"Puzzles.app/Contents/MacOS/Puzzles" if OS.mac?
  end

  test do
    if OS.mac?
      assert_predicate prefix/"Puzzles.app/Contents/MacOS/Puzzles", :executable?
    else
      return if ENV["HOMEBREW_GITHUB_ACTIONS"]

      assert_match "Mines, from Simon Tatham's Portable Puzzle Collection", shell_output(bin/"mines")
    end
  end
end
