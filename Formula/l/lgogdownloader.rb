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
    manifest_sha256 "196b1175ebd86b89922a334828b5027231f0c8a3b09a0ae0133b745bae1ac8ef"
    sha256 cellar: :any, arm64_golden_gate: "c8e72d0fa6d02ca9974679511e777dc4e6c5d8fecd586057be00a92e5cab65ed"
    sha256 cellar: :any, arm64_tahoe:       "44b94829fdbff94a2ffb314a795c24baaed2de66e8cdf893d20f4762b70d6185"
    sha256 cellar: :any, arm64_sequoia:     "0d3e63d80b3e28194d44ad1da44d2d062ee7be83a5777ad47900a9d1bda1e029"
    sha256 cellar: :any, arm64_linux:       "060ed2e99b9a12881500b33568e393e1d05ed3ef5f0ce9247785b5e3e1bc6612"
    sha256 cellar: :any, x86_64_linux:      "7c80a75d5dd10bbcca86d8eda448c01c4aba12af9defc4febec495aeb53d43b0"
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
