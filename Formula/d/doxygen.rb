class Doxygen < Formula
  desc "Generate documentation for several programming languages"
  homepage "https://www.doxygen.nl/"
  url "https://doxygen.nl/files/doxygen-1.19.0.src.tar.gz"
  mirror "https://downloads.sourceforge.net/project/doxygen/rel-1.19.0/doxygen-1.19.0.src.tar.gz"
  sha256 "cc251f5cb22e567494d4438d4974fed676b89233bcbd1bcedc75fd5aff2a7f21"
  license "GPL-2.0-only"
  compatibility_version 1
  head "https://github.com/doxygen/doxygen.git", branch: "master"

  livecheck do
    url "https://www.doxygen.nl/download.html"
    regex(/href=.*?doxygen[._-]v?(\d+(?:\.\d+)+)[._-]src\.t/i)
  end

  bottle do
    manifest_sha256 "ec545287b3216f4174c1ac6a17c65c67cd2f941eb4a05fed4158ffa3a6bcd4c0"
    sha256 cellar: :any, arm64_golden_gate: "d1eb178d1d0b2dbf8d256befe5ba871c61c128220577b81408d49ddfed46b9b2"
    sha256 cellar: :any, arm64_tahoe:       "f40563e27c075889e1c598ba4be5187c3e60862db1519fd1c07a261749f9f5b6"
    sha256 cellar: :any, arm64_sequoia:     "33e0e93ebbb38ea18b5aaa038bb80646b5ce2fa2cdd5ee34cc25afb249d91c6f"
    sha256 cellar: :any, arm64_linux:       "1de3b012446bc3ae33e4ea9624092da6fb9981109059734e84dee1f1a4d1ca0f"
    sha256 cellar: :any, x86_64_linux:      "ef4da68abbf647f879351c6edbf885590ec97f9d9753b6c44aadad88fe6c3272"
  end

  depends_on "bison" => :build
  depends_on "cmake" => :build
  depends_on "fmt"
  depends_on "spdlog"

  uses_from_macos "flex" => :build, since: :big_sur
  uses_from_macos "python" => :build
  uses_from_macos "sqlite"

  deny_network_access!

  def install
    # Remove bundled dependencies
    rm_r(%w[
      deps/fmt
      deps/spdlog
      deps/sqlite3
    ])

    args = %W[
      -DPython_EXECUTABLE=#{which("python3")}
      -Duse_sys_fmt=ON
      -Duse_sys_spdlog=ON
      -Duse_sys_sqlite3=ON
    ]

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"doxygen", "-g"
    system bin/"doxygen", "Doxyfile"
  end
end
