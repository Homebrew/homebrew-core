class Lgogdownloader < Formula
  desc "Unofficial downloader for GOG.com games"
  homepage "https://sites.google.com/site/gogdownloader/"
  url "https://github.com/Sude-/lgogdownloader/releases/download/v3.21/lgogdownloader-3.21.tar.gz"
  sha256 "1d02d5a0491915bc645a91706b73224a6bc65670b5bceda77956c295177da6df"
  license "WTFPL"
  revision 2
  head "https://github.com/Sude-/lgogdownloader.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?lgogdownloader[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "06b9c82bd4aa2506191f25142bb7fe62d5c3b80531e97fcd6d7d3450e77d6b57"
    sha256 cellar: :any, arm64_golden_gate: "95c7811f161b5f673c937aa447f4ce7503fb1a25c33b5634625e38f3a6fd3d08"
    sha256 cellar: :any, arm64_tahoe:       "3cc1c530e540fff50b57b483e1917b0ddb18fd6d127a7078763e8c01809364b5"
    sha256 cellar: :any, arm64_sequoia:     "e57f9576e107ca76aabd1931c2f5d24271b5d356f0750a4cc8c9870bbc539604"
    sha256 cellar: :any, arm64_linux:       "8a3c27d306249fddb90ddc5f38e449ddebde3d658d9a431b52b313fa66b3f1e1"
    sha256 cellar: :any, x86_64_linux:      "bf5816ae908d9fa1648d3b1a4d1541b16a0fce21eebffd6876969fb00e970048"
  end

  depends_on "cmake" => :build
  depends_on "help2man" => :build
  depends_on "pkgconf" => :build
  depends_on "boost"
  depends_on "jsoncpp"
  depends_on "rhash"
  depends_on "tidy-html5"
  depends_on "tinyxml2"

  uses_from_macos "curl"

  allow_network_access! :test

  def install
    args = %W[
      -DJSONCPP_INCLUDE_DIR=#{formula_opt_include("jsoncpp")}
      -DBoost_INCLUDE_DIR=#{formula_opt_include("boost")}
    ]
    # Reduce overlinking to xz and zstd
    args << "-DCMAKE_EXE_LINKER_FLAGS=-Wl,-dead_strip_dylibs" if OS.mac?

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    require "pty"

    ENV["XDG_CONFIG_HOME"] = testpath
    reader, writer = PTY.spawn(bin/"lgogdownloader", "--list", "--retries", "1")
    writer.write <<~EOS
      test@example.com
      secret
      https://auth.gog.com/auth?client_id=xxx
    EOS
    writer.close
    lastline = ""
    begin
      reader.each_line { |line| lastline = line }
    rescue Errno::EIO
      # GNU/Linux raises EIO when read is done on closed pty
    end
    assert_equal "Galaxy: Login failed", lastline.chomp
    reader.close
  end
end
