class Avrdude < Formula
  desc "Atmel AVR MCU programmer"
  homepage "https://www.nongnu.org/avrdude/"
  url "https://github.com/avrdudes/avrdude/archive/refs/tags/v8.3.tar.gz"
  sha256 "6c6fe3606f2ef331e502fb9c1d418ba09eb9705e811efbe18259025a9787ee3d"
  license "GPL-2.0-or-later"
  head "https://github.com/avrdudes/avrdude.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "d1a976efbd6c125fc5e9e6951341c6f8512e6879b972671bd36c98bb3db87603"
    sha256 arm64_golden_gate: "4ab8f89626bfa6c2d7ccb2a3331f97c081bab6b855004a8c3d5440311ab646d7"
    sha256 arm64_tahoe:       "cd5a80907ad4e36a92ab9a9a17a206b1a04934f7ed26cbf011a87bed3b33aa51"
    sha256 arm64_sequoia:     "e43572cde3c45ed59c4fbe27d42bea28d84e890b4c941e46afdcfacf15f0be76"
    sha256 arm64_linux:       "f17101d776e2fd86b67e1452163ee04f30737d6c3417cfc18e1882ebeef01a55"
    sha256 x86_64_linux:      "283b4e9c6e41d5567176b31730de7e225534249772b896dc986450d5f70732b0"
  end

  depends_on "cmake" => :build
  depends_on "hidapi"
  depends_on "libftdi"
  depends_on "libserialport"
  depends_on "libusb"
  depends_on "libusb-compat"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build

  on_macos do
    # https://github.com/avrdudes/avrdude/issues/1653
    depends_on "libelf" => :build
  end

  on_linux do
    depends_on "elfutils"
    depends_on "readline"
  end

  deny_network_access!

  def install
    args = std_cmake_args + ["-DCMAKE_INSTALL_SYSCONFDIR=#{etc}"]
    shared_args = ["-DBUILD_SHARED_LIBS=ON", "-DCMAKE_INSTALL_RPATH=#{rpath}"]
    shared_args << "-DCMAKE_SHARED_LINKER_FLAGS=-Wl,-undefined,dynamic_lookup" if OS.mac?

    system "cmake", "-S", ".", "-B", "build/shared", *args, *shared_args
    system "cmake", "--build", "build/shared"
    system "cmake", "--install", "build/shared"

    system "cmake", "-S", ".", "-B", "build/static", *args
    system "cmake", "--build", "build/static"
    lib.install "build/static/src/libavrdude.a"
  end

  test do
    output = shell_output("#{bin}/avrdude -c jtag2 -p x16a4 2>&1", 1).strip
    refute_match "avrdude was compiled without usb support", output
    assert_match "Avrdude done.  Thank you.", output
  end
end
