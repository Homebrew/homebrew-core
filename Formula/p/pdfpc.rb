class Pdfpc < Formula
  desc "Presenter console with multi-monitor support for PDF files"
  homepage "https://pdfpc.github.io/"
  url "https://github.com/pdfpc/pdfpc/archive/refs/tags/v4.8.0.tar.gz"
  sha256 "f1c23490f223e11db9e8067b2c6205a4d2b56d95d3aa99d688bec7afb32ea8bf"
  license "GPL-3.0-or-later"
  head "https://github.com/pdfpc/pdfpc.git", branch: "master"

  bottle do
    manifest_sha256 "2a0203b5a33fc94b406bcc6fabc806bf970e2ad14c094fa1ec38e6ac2aa1db70"
    sha256 arm64_golden_gate: "5177a7c12c0c8d044649ca2d0ea7bf58f120f3b4306cedb0263e6d5ec23b9ba8"
    sha256 arm64_tahoe:       "fd80af9d96fc25eb1ab79ac77b507a113222e8c127bf8debb8f9f749d17e0cd7"
    sha256 arm64_sequoia:     "5a0cf68f6a7665cfd697abf1898311c473f0307cf7b93c80ec2b51679613c015"
    sha256 arm64_linux:       "fbe1e4b8759a6343ec8310aa8883b7403e27dbe88b88e37d00887b34c94f50cf"
    sha256 x86_64_linux:      "1d58b8b463fb1aeadd7e4551f8cfaae723f84c35199751dbb6a0dbcdb34d820a"
  end

  depends_on "cmake" => :build
  depends_on "vala" => :build

  depends_on "cairo"
  depends_on "discount"
  depends_on "gdk-pixbuf"
  depends_on "glib"
  depends_on "gstreamer"
  depends_on "gtk+3"
  depends_on "json-glib"
  depends_on "libgee"
  depends_on "librsvg"
  depends_on "libx11"
  depends_on "pango"
  depends_on "poppler"

  on_macos do
    depends_on "at-spi2-core"
    depends_on "gettext"
    depends_on "harfbuzz"
  end

  on_linux do
    depends_on "xorg-server" => :test
    depends_on "webkitgtk"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DCMAKE_INSTALL_SYSCONFDIR=#{etc}",
                    "-DMDVIEW=#{OS.linux?}", # Needs webkitgtk
                    "-DMOVIES=ON",
                    "-DREST=OFF",
                     *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    cmd = "#{bin}/pdfpc --version"
    cmd = "#{formula_opt_bin("xorg-server")}/xvfb-run #{cmd}" if OS.linux? && ENV.exclude?("DISPLAY")
    assert_match version.to_s, shell_output(cmd)
  end
end
