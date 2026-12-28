class Cmake < Formula
  desc "Cross-platform make"
  homepage "https://www.cmake.org/"
  url "https://github.com/Kitware/CMake/releases/download/v4.5.2/cmake-4.5.2.tar.gz"
  mirror "http://fresh-center.net/linux/misc/cmake-4.5.2.tar.gz"
  mirror "http://fresh-center.net/linux/misc/legacy/cmake-4.5.2.tar.gz"
  sha256 "643d30d1e939eaf827a9a8c4f1ec3ff67c2f6df9f8b90dc523f2c37eb545a2a7"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://gitlab.kitware.com/cmake/cmake.git", branch: "master"

  # The "latest" release on GitHub has been an unstable version before, and
  # there have been delays between the creation of a tag and the corresponding
  # release, so we check the website's downloads page instead.
  livecheck do
    url "https://cmake.org/download/"
    regex(/href=.*?cmake[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "c40355297b0c5f6752f12aa5c5e077ae3f8ea22f8bcc7a034acae71580d4f39a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "71d414bdfdafb704d85276f634f10edc1defbac7aaf565f73af42e0efc605f0b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5f4f1f9180382cc194ab7c3e4e8c21ada80b865aef14bac01f92a869cf31abbf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9142ef47cef4ed28ac4ab22baa0171da755cd707e11336cc5a22378ee589fe83"
    sha256 cellar: :any,                 arm64_linux:       "25690cce8597cb8ddc24e470e4e7874a4acf5b7b9c68757d35395dcef3bf7fd3"
    sha256 cellar: :any,                 x86_64_linux:      "06e88a3dfcd36ee752b6486c2d1ad3fce3b47daef8e8c940c2c2614c1c94ee5a"
  end

  uses_from_macos "ncurses"

  on_linux do
    depends_on "openssl@4"
  end

  deny_network_access!

  def install
    args = %W[
      --prefix=#{prefix}
      --no-system-libs
      --parallel=#{ENV.make_jobs}
      --datadir=/share/cmake
      --docdir=/share/doc/cmake
      --mandir=/share/man
    ]
    if OS.mac?
      args += %w[
        --system-zlib
        --system-bzip2
        --system-curl
      ]
    end

    system "./bootstrap", *args, "--", *std_cmake_args,
                                       "-DCMake_INSTALL_BASH_COMP_DIR=#{bash_completion}",
                                       "-DCMake_INSTALL_EMACS_DIR=#{elisp}",
                                       "-DCMake_BUILD_LTO=ON"
    system "make"
    system "make", "install"

    # Move ctest completion because of problems with macOS system bash 3
    (share/"bash-completion/completions").install bash_completion/"ctest"
  end

  def caveats
    <<~EOS
      To install the CMake documentation, run:
        brew install cmake-docs
    EOS
  end

  test do
    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION #{version.major_minor})
      find_package(Ruby)
    CMAKE
    system bin/"cmake", "."

    # These should be supplied in a separate cmake-docs formula.
    refute_path_exists doc/"html"
    refute_path_exists man
  end
end
