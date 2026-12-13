class Spek < Formula
  desc "Acoustic spectrum analyser"
  homepage "https://www.spek.cc"
  url "https://github.com/alexkay/spek/releases/download/v0.8.5/spek-0.8.5.tar.xz"
  sha256 "1bccf85a14a01af8f2f30476cbad004e8bf6031f500e562bbe5bbd1e5eb16c59"
  license "GPL-3.0-or-later"
  revision 10

  bottle do
    manifest_sha256 "75e9a14f72bc00ae020adcf7f4966db51821165dbcf789a586e75d1ce629e496"
    sha256 cellar: :any, arm64_golden_gate: "243b02b6434f676f6bfba559d23ea8f86bf0188225b194737b8c3c23be05a5f7"
    sha256 cellar: :any, arm64_tahoe:       "2f14e4e575e8e26a56b51a58acbfb56fa58da488de5fcaf7366feb0afefb6835"
    sha256 cellar: :any, arm64_sequoia:     "3538ce89e539ba00f23f155eef4029b730c22251e4cd8f9a5eea74298e254d56"
    sha256 cellar: :any, arm64_linux:       "d0d2884fb700148120854250a9f737f0e833f22374f09533431193dc495e482c"
    sha256 cellar: :any, x86_64_linux:      "dd276f94bc5f56df104d8e644653499dfb8af36ad11877ef1cf5aebf4c9e210e"
  end

  depends_on "gettext" => :build
  depends_on "pkgconf" => :build
  depends_on "ffmpeg"
  depends_on "wxwidgets"

  on_linux do
    depends_on "xorg-server" => :test
  end

  # Apply commit from open PR for FFmpeg 8 support similar to FreeBSD and NixOS.
  patch do
    url "https://github.com/alexkay/spek/commit/df8402575f1550d79c751051e9006fd3b7fa0fe0.patch?full_index=1"
    sha256 "1ec33c6a2c0dd6d445368e233a3c0855c4607af902e2ca5dd48b2472df7df797"
    type :unofficial
    resolves "https://github.com/alexkay/spek/pull/338"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    # Cannot run any useful test within macOS sandbox
    spek = bin/"spek"
    assert_path_exists spek
    return if OS.mac?

    IO.pipe do |read_io, write_io|
      pid = spawn(formula_opt_bin("xorg-server")/"Xvfb", "-displayfd", write_io.fileno.to_s, write_io => write_io)
      write_io.close
      ENV["DISPLAY"] = ":#{read_io.read.strip}"
      assert_match "Spek version #{version}", shell_output("#{spek} --version")
    ensure
      if pid
        Process.kill "TERM", pid
        Process.wait pid
      end
    end
  end
end
