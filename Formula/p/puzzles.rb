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
    manifest_sha256 "5f3fe097c673d85f2e8ce2ab537a7c84c86663133d62dac84cc6405dd217cbbe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4bdb4545d4ffe349da92f17373baeb590fe8615c929e45ce6dbdc0e385747a31"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2098f3eec2142d1dcb2a4e50476fc61175f53d7d18fd41c44818fbe2df7cb911"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e965828f415d5cbcb428a87020187fe528b9933f2bf167c2ad3b03819a20875c"
    sha256                               arm64_linux:       "451b5ba87113f54927d9f7a0618cd9e19e4c6dc6e6c8c749629185ed794b3d14"
    sha256                               x86_64_linux:      "ab440b68d2d4e26d09ed346d99e4697e7966e1334ff833a2a255e01542d212e3"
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
