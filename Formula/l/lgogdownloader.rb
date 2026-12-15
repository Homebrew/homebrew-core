class Lgogdownloader < Formula
  desc "Unofficial downloader for GOG.com games"
  homepage "https://sites.google.com/site/gogdownloader/"
  url "https://github.com/Sude-/lgogdownloader/releases/download/v3.21/lgogdownloader-3.21.tar.gz"
  sha256 "1d02d5a0491915bc645a91706b73224a6bc65670b5bceda77956c295177da6df"
  license "WTFPL"
  revision 1
  head "https://github.com/Sude-/lgogdownloader.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?lgogdownloader[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "6f8d15bf9c8fb812842f8120de43fc5b326d957e60619d414b4c1d430a8c5996"
    sha256 cellar: :any, arm64_golden_gate: "3096a5f6d06e112e7571f9ed0b75bdf3bfc5599aa1cc9f75a8f08b8d5ce82a79"
    sha256 cellar: :any, arm64_tahoe:       "4fcf3519b06fff1143c0cc6c26aa97c9669324121e4d9d32c41dbba207b7d7a2"
    sha256 cellar: :any, arm64_sequoia:     "f4f22a27fd5934ef92e371d7d7102f50e94075ef703b5198600cbd5b3aa63b8a"
    sha256 cellar: :any, arm64_linux:       "4a4d502000ad989cc800cbda7c3eb4062d26e1d60ff5f377cf740683a3142542"
    sha256 cellar: :any, x86_64_linux:      "41228bce25ffbdda6470b3211f082efa8065b82ce1158603c52356ddc413fb62"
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
